import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/exceptions.dart';

abstract interface class NotificationsRemoteDataSource {
  Stream<List<AppNotificationEntity>> watchNotifications(String userId);
  Future<void> markRead(String userId, String notificationId);
  Future<void> markAllRead(String userId);
  Future<void> deleteNotification(String userId, String notificationId);
  Future<AppNotificationEntity> createNotification({
    required String userId,
    required String title,
    required String body,
    String? type,
    Map<String, String>? data,
  });
  Future<void> notifyCircleMembers({
    required String circleId,
    required String title,
    required String body,
    String? type,
    String? excludeUserId,
    Map<String, String>? data,
  });
}

class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  NotificationsRemoteDataSourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;
  final FirebaseFirestore _firestore;

  @override
  Stream<List<AppNotificationEntity>> watchNotifications(String userId) {
    // Client-side sort avoids a composite index requirement.
    return _firestore
        .collection(FirestorePaths.notifications(userId))
        .snapshots()
        .map((snap) {
      final items = snap.docs.map((d) {
        final data = d.data();
        final rawData = data['data'];
        return AppNotificationEntity(
          id: d.id,
          userId: userId,
          title: data['title'] as String? ?? '',
          body: data['body'] as String? ?? '',
          createdAt:
              (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          type: data['type'] as String?,
          data: rawData is Map
              ? rawData.map((k, v) => MapEntry(k.toString(), v.toString()))
              : const {},
          readAt: (data['readAt'] as Timestamp?)?.toDate(),
        );
      }).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    });
  }

  @override
  Future<void> markRead(String userId, String notificationId) async {
    await _firestore.doc(FirestorePaths.notification(userId, notificationId)).set({
      'readAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> markAllRead(String userId) async {
    final snap =
        await _firestore.collection(FirestorePaths.notifications(userId)).get();
    if (snap.docs.isEmpty) return;
    final batch = _firestore.batch();
    for (final doc in snap.docs) {
      if (doc.data()['readAt'] == null) {
        batch.set(doc.reference, {
          'readAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }
    await batch.commit();
  }

  @override
  Future<void> deleteNotification(String userId, String notificationId) async {
    await _firestore
        .doc(FirestorePaths.notification(userId, notificationId))
        .delete();
  }

  @override
  Future<AppNotificationEntity> createNotification({
    required String userId,
    required String title,
    required String body,
    String? type,
    Map<String, String>? data,
  }) async {
    try {
      final ref =
          _firestore.collection(FirestorePaths.notifications(userId)).doc();
      final now = DateTime.now();
      await ref.set({
        'title': title,
        'body': body,
        'type': type,
        'data': data ?? {},
        'createdAt': FieldValue.serverTimestamp(),
      });
      return AppNotificationEntity(
        id: ref.id,
        userId: userId,
        title: title,
        body: body,
        createdAt: now,
        type: type,
        data: data ?? const {},
      );
    } catch (e) {
      throw ServerException('Failed to create notification: $e');
    }
  }

  @override
  Future<void> notifyCircleMembers({
    required String circleId,
    required String title,
    required String body,
    String? type,
    String? excludeUserId,
    Map<String, String>? data,
  }) async {
    try {
      final members =
          await _firestore.collection(FirestorePaths.members(circleId)).get();
      final batch = _firestore.batch();
      for (final doc in members.docs) {
        if (excludeUserId != null && doc.id == excludeUserId) continue;
        final ref =
            _firestore.collection(FirestorePaths.notifications(doc.id)).doc();
        batch.set(ref, {
          'title': title,
          'body': body,
          'type': type,
          'data': {
            ...?data,
            'circleId': circleId,
          },
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    } catch (e) {
      throw ServerException('Failed to notify circle: $e');
    }
  }
}
