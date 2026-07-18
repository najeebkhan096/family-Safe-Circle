import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/exceptions.dart';

abstract interface class CirclePermissionRemoteDataSource {
  Stream<List<CirclePermissionEntity>> watchPermissions(String userId);
  Future<List<CirclePermissionEntity>> getPermissions(String userId);
  Future<void> setPermission(CirclePermissionEntity permission);
}

class CirclePermissionRemoteDataSourceImpl
    implements CirclePermissionRemoteDataSource {
  CirclePermissionRemoteDataSourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Stream<List<CirclePermissionEntity>> watchPermissions(String userId) {
    return _firestore
        .collection(FirestorePaths.circlePermissions(userId))
        .snapshots()
        .map(
          (snap) => snap.docs.map((d) {
            final data = d.data();
            return CirclePermissionEntity(
              circleId: d.id,
              userId: userId,
              mode: switch (data['mode'] as String?) {
                'paused' => SharingMode.paused,
                'invisible' => SharingMode.invisible,
                _ => SharingMode.live,
              },
              expiresAt: (data['expiresAt'] as Timestamp?)?.toDate(),
            );
          }).toList(),
        );
  }

  @override
  Future<List<CirclePermissionEntity>> getPermissions(String userId) async {
    final snap =
        await _firestore.collection(FirestorePaths.circlePermissions(userId)).get();
    return snap.docs.map((d) {
      final data = d.data();
      return CirclePermissionEntity(
        circleId: d.id,
        userId: userId,
        mode: switch (data['mode'] as String?) {
          'paused' => SharingMode.paused,
          'invisible' => SharingMode.invisible,
          _ => SharingMode.live,
        },
        expiresAt: (data['expiresAt'] as Timestamp?)?.toDate(),
      );
    }).toList();
  }

  @override
  Future<void> setPermission(CirclePermissionEntity permission) async {
    try {
      await _firestore
          .doc(FirestorePaths.circlePermission(permission.userId, permission.circleId))
          .set({
        'mode': permission.mode.name,
        if (permission.expiresAt != null)
          'expiresAt': Timestamp.fromDate(permission.expiresAt!),
        if (permission.expiresAt == null) 'expiresAt': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw ServerException('Failed to update permission: $e');
    }
  }
}
