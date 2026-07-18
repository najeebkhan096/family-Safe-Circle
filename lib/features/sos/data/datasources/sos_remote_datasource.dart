import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/exceptions.dart';
import 'package:familysafecircle/core/network/cloud_function_client.dart';
import 'package:familysafecircle/features/notifications/data/datasources/notifications_remote_datasource.dart';

abstract interface class SosRemoteDataSource {
  Future<SosEvent> triggerSos({
    required String circleId,
    required String memberId,
    GeoPointEntity? location,
    String? message,
  });
  Future<void> resolveSos({required String circleId, required String sosId, required String resolvedBy});
  Stream<List<SosEvent>> watchActiveSos(String circleId);
}

class SosRemoteDataSourceImpl implements SosRemoteDataSource {
  SosRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    CloudFunctionClient? cloudFunctions,
    NotificationsRemoteDataSource? notifications,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _cloudFunctions = cloudFunctions ?? StubCloudFunctionClient(),
        _notifications = notifications;

  final FirebaseFirestore _firestore;
  final CloudFunctionClient _cloudFunctions;
  final NotificationsRemoteDataSource? _notifications;

  @override
  Future<SosEvent> triggerSos({
    required String circleId,
    required String memberId,
    GeoPointEntity? location,
    String? message,
  }) async {
    try {
      final ref = _firestore.collection(FirestorePaths.sos(circleId)).doc();
      final event = SosEvent(
        id: ref.id,
        circleId: circleId,
        memberId: memberId,
        createdAt: DateTime.now(),
        location: location,
        message: message,
      );
      await ref.set({
        'memberId': memberId,
        'message': message,
        if (location != null) ...{'lat': location.lat, 'lng': location.lng},
        'createdAt': FieldValue.serverTimestamp(),
      });
      await _firestore.doc(FirestorePaths.member(circleId, memberId)).set(
        {'status': MemberStatus.sos.name},
        SetOptions(merge: true),
      );

      // Client-first fan-out: write in-app notifications for every other member.
      final memberDoc =
          await _firestore.doc(FirestorePaths.member(circleId, memberId)).get();
      final memberName = memberDoc.data()?['name'] as String? ?? 'A family member';
      await _notifications?.notifyCircleMembers(
        circleId: circleId,
        title: 'SOS — $memberName needs help',
        body: message?.isNotEmpty == true
            ? message!
            : '$memberName triggered an emergency alert.',
        type: 'sos',
        excludeUserId: memberId,
        data: {
          'sosId': ref.id,
          'memberId': memberId,
        },
      );

      await _cloudFunctions.fanOutSos(circleId: circleId, sosId: ref.id);
      return event;
    } catch (e) {
      throw ServerException('Failed to trigger SOS: $e');
    }
  }

  @override
  Future<void> resolveSos({
    required String circleId,
    required String sosId,
    required String resolvedBy,
  }) async {
    await _firestore.doc(FirestorePaths.sosEvent(circleId, sosId)).update({
      'resolvedAt': FieldValue.serverTimestamp(),
      'resolvedBy': resolvedBy,
    });
  }

  @override
  Stream<List<SosEvent>> watchActiveSos(String circleId) {
    return _firestore
        .collection(FirestorePaths.sos(circleId))
        .where('resolvedAt', isNull: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) {
              final data = d.data();
              return SosEvent(
                id: d.id,
                circleId: circleId,
                memberId: data['memberId'] as String? ?? '',
                createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
                location: data['lat'] != null
                    ? GeoPointEntity(
                        lat: (data['lat'] as num).toDouble(),
                        lng: (data['lng'] as num).toDouble(),
                      )
                    : null,
                message: data['message'] as String?,
              );
            }).toList());
  }
}
