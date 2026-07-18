import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/exceptions.dart';
import 'package:familysafecircle/core/network/cloud_function_client.dart';
import 'package:familysafecircle/features/family/data/models/member_model.dart';

abstract interface class FamilyRemoteDataSource {
  Stream<List<FamilyMember>> watchMembers(String circleId);
  Future<CircleEntity?> getCircle(String circleId);
  Future<CircleEntity> createCircle({
    required String name,
    required String ownerId,
    required String memberName,
    UserRole role = UserRole.parent,
    CircleType type = CircleType.family,
    String? imageUrl,
    String? colorKey,
  });
  Future<CircleEntity> joinCircleByCode({
    required String code,
    required String userId,
    required String memberName,
    UserRole role = UserRole.family,
  });
  Future<String> getInviteCode(String circleId);
  Future<void> updateSharingMode({
    required String circleId,
    required String userId,
    required SharingMode mode,
  });
}

class FamilyRemoteDataSourceImpl implements FamilyRemoteDataSource {
  FamilyRemoteDataSourceImpl({
    FirebaseFirestore? firestore,
    CloudFunctionClient? cloudFunctions,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _cloudFunctions = cloudFunctions ?? StubCloudFunctionClient();

  final FirebaseFirestore _firestore;
  final CloudFunctionClient _cloudFunctions;

  @override
  Stream<List<FamilyMember>> watchMembers(String circleId) {
    return _firestore
        .collection(FirestorePaths.members(circleId))
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => MemberModel.fromFirestore(d.id, d.data()).toEntity())
            .toList());
  }

  @override
  Future<CircleEntity?> getCircle(String circleId) async {
    final doc = await _firestore.doc(FirestorePaths.circle(circleId)).get();
    if (!doc.exists || doc.data() == null) return null;
    final data = doc.data()!;
    return CircleEntity(
      id: doc.id,
      name: data['name'] as String? ?? 'Circle',
      ownerId: data['ownerId'] as String? ?? '',
      memberIds: List<String>.from(data['memberIds'] ?? []),
      inviteCode: data['inviteCode'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      subscriptionTier: data['subscriptionTier'] == 'premium'
          ? SubscriptionTier.premium
          : SubscriptionTier.free,
      type: _circleType(data['type'] as String?),
      imageUrl: data['imageUrl'] as String?,
      colorKey: data['colorKey'] as String?,
    );
  }

  static CircleType _circleType(String? value) => switch (value) {
        'friends' => CircleType.friends,
        'travel' => CircleType.travel,
        'custom' => CircleType.custom,
        _ => CircleType.family,
      };

  @override
  Future<CircleEntity> createCircle({
    required String name,
    required String ownerId,
    required String memberName,
    UserRole role = UserRole.parent,
    CircleType type = CircleType.family,
    String? imageUrl,
    String? colorKey,
  }) async {
    try {
      final ref = _firestore.collection(FirestorePaths.circles).doc();
      final code = await _cloudFunctions.mintInviteCode(
        circleId: ref.id,
        createdBy: ownerId,
      );
      final resolvedColor = colorKey ?? switch (type) {
            CircleType.family => 'teal',
            CircleType.friends => 'violet',
            CircleType.travel => 'warning',
            CircleType.custom => 'primary',
          };
      final defaultShare =
          type == CircleType.family ? SharingMode.live : SharingMode.paused;
      final circle = CircleEntity(
        id: ref.id,
        name: name,
        ownerId: ownerId,
        memberIds: [ownerId],
        inviteCode: code,
        createdAt: DateTime.now(),
        type: type,
        imageUrl: imageUrl,
        colorKey: resolvedColor,
      );
      await ref.set({
        'name': name,
        'ownerId': ownerId,
        'memberIds': [ownerId],
        'inviteCode': code,
        'type': type.name,
        'colorKey': resolvedColor,
        if (imageUrl != null) 'imageUrl': imageUrl,
        'createdAt': FieldValue.serverTimestamp(),
        'subscriptionTier': 'free',
      });
      await _firestore.doc(FirestorePaths.member(ref.id, ownerId)).set({
        'name': memberName,
        'status': 'online',
        'role': role.name,
        'battery': 100,
        'distanceKm': 0,
        'sharingMode': defaultShare.name,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await _firestore.doc(FirestorePaths.circlePermission(ownerId, ref.id)).set({
        'mode': defaultShare.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await _firestore.doc(FirestorePaths.globalInvite(code)).set({
        'circleId': ref.id,
        'createdBy': ownerId,
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });
      await _firestore.doc(FirestorePaths.user(ownerId)).set(
        {
          'activeCircleId': ref.id,
          'circleIds': FieldValue.arrayUnion([ref.id]),
        },
        SetOptions(merge: true),
      );
      await _firestore.collection(FirestorePaths.notifications(ownerId)).add({
        'title': 'Welcome to $name',
        'body': 'Your ${type.name} circle is ready. Invite people to stay connected.',
        'type': 'family',
        'data': {'circleId': ref.id},
        'createdAt': FieldValue.serverTimestamp(),
      });
      return circle;
    } catch (e) {
      throw ServerException('Failed to create circle: $e');
    }
  }

  @override
  Future<CircleEntity> joinCircleByCode({
    required String code,
    required String userId,
    required String memberName,
    UserRole role = UserRole.family,
  }) async {
    try {
      final query = await _firestore
          .collection(FirestorePaths.circles)
          .where('inviteCode', isEqualTo: code.trim().toUpperCase())
          .limit(1)
          .get();
      if (query.docs.isEmpty) {
        throw const ServerException('Invalid invite code');
      }
      final doc = query.docs.first;
      final type = _circleType(doc.data()['type'] as String?);
      final defaultShare =
          type == CircleType.family ? SharingMode.live : SharingMode.paused;
      await _firestore.doc(FirestorePaths.member(doc.id, userId)).set({
        'name': memberName,
        'status': 'online',
        'role': role.name,
        'battery': 100,
        'distanceKm': 0,
        'sharingMode': defaultShare.name,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await _firestore.doc(FirestorePaths.circle(doc.id)).update({
        'memberIds': FieldValue.arrayUnion([userId]),
      });
      await _firestore.doc(FirestorePaths.circlePermission(userId, doc.id)).set({
        'mode': defaultShare.name,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await _firestore.doc(FirestorePaths.user(userId)).set(
        {
          'activeCircleId': doc.id,
          'circleIds': FieldValue.arrayUnion([doc.id]),
        },
        SetOptions(merge: true),
      );
      final circle = await getCircle(doc.id);
      await _firestore.collection(FirestorePaths.notifications(userId)).add({
        'title': 'You joined ${circle?.name ?? 'a circle'}',
        'body': 'You are now connected with your circle.',
        'type': 'friend_joined',
        'data': {'circleId': doc.id},
        'createdAt': FieldValue.serverTimestamp(),
      });
      // Notify other members
      final memberIds = List<String>.from(doc.data()['memberIds'] ?? []);
      for (final mid in memberIds) {
        if (mid == userId) continue;
        await _firestore.collection(FirestorePaths.notifications(mid)).add({
          'title': '$memberName joined',
          'body': '${circle?.name ?? 'Your circle'} has a new member.',
          'type': 'friend_joined',
          'data': {'circleId': doc.id, 'memberId': userId},
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return circle!;
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to join circle: $e');
    }
  }

  @override
  Future<String> getInviteCode(String circleId) async {
    final circle = await getCircle(circleId);
    if (circle?.inviteCode != null) return circle!.inviteCode!;
    final code = await _cloudFunctions.mintInviteCode(
      circleId: circleId,
      createdBy: circle?.ownerId ?? '',
    );
    await _firestore.doc(FirestorePaths.circle(circleId)).update({'inviteCode': code});
    return code;
  }

  @override
  Future<void> updateSharingMode({
    required String circleId,
    required String userId,
    required SharingMode mode,
  }) async {
    try {
      await _firestore.doc(FirestorePaths.member(circleId, userId)).set({
        'sharingMode': mode.name,
        'status': mode == SharingMode.live
            ? MemberStatus.online.name
            : mode == SharingMode.paused
                ? MemberStatus.paused.name
                : MemberStatus.offline.name,
      }, SetOptions(merge: true));
    } catch (e) {
      throw ServerException('Failed to update sharing mode: $e');
    }
  }
}
