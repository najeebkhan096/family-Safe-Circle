import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/exceptions.dart';

abstract interface class FriendRemoteDataSource {
  Stream<List<FriendshipEntity>> watchFriends(String userId);
  Stream<List<FriendRequestEntity>> watchIncomingRequests(String userId);
  Stream<List<FriendRequestEntity>> watchOutgoingRequests(String userId);
  Future<void> sendRequest({
    required String fromUserId,
    required String fromName,
    required String toEmailOrId,
  });
  Future<void> acceptRequest(FriendRequestEntity request);
  Future<void> rejectRequest(String requestId);
  Future<void> removeFriend({
    required String userId,
    required String friendId,
  });
}

class FriendRemoteDataSourceImpl implements FriendRemoteDataSource {
  FriendRemoteDataSourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Stream<List<FriendshipEntity>> watchFriends(String userId) {
    return _firestore.collection(FirestorePaths.userFriends(userId)).snapshots().map(
          (snap) => snap.docs.map((d) {
            final data = d.data();
            return FriendshipEntity(
              userId: userId,
              friendId: d.id,
              friendName: data['friendName'] as String? ?? 'Friend',
              friendAvatarUrl: data['friendAvatarUrl'] as String?,
              since: (data['since'] as Timestamp?)?.toDate(),
            );
          }).toList(),
        );
  }

  @override
  Stream<List<FriendRequestEntity>> watchIncomingRequests(String userId) {
    return _firestore
        .collection(FirestorePaths.friendRequests)
        .where('toUserId', isEqualTo: userId)
        .where('status', isEqualTo: FriendRequestStatus.pending.name)
        .snapshots()
        .map((snap) => snap.docs.map(_requestFromDoc).toList());
  }

  @override
  Stream<List<FriendRequestEntity>> watchOutgoingRequests(String userId) {
    return _firestore
        .collection(FirestorePaths.friendRequests)
        .where('fromUserId', isEqualTo: userId)
        .where('status', isEqualTo: FriendRequestStatus.pending.name)
        .snapshots()
        .map((snap) => snap.docs.map(_requestFromDoc).toList());
  }

  FriendRequestEntity _requestFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final data = d.data();
    return FriendRequestEntity(
      id: d.id,
      fromUserId: data['fromUserId'] as String? ?? '',
      toUserId: data['toUserId'] as String? ?? '',
      status: switch (data['status'] as String?) {
        'accepted' => FriendRequestStatus.accepted,
        'rejected' => FriendRequestStatus.rejected,
        _ => FriendRequestStatus.pending,
      },
      fromName: data['fromName'] as String?,
      toName: data['toName'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  @override
  Future<void> sendRequest({
    required String fromUserId,
    required String fromName,
    required String toEmailOrId,
  }) async {
    try {
      final query = toEmailOrId.contains('@')
          ? await _firestore
              .collection(FirestorePaths.users)
              .where('email', isEqualTo: toEmailOrId.trim().toLowerCase())
              .limit(1)
              .get()
          : await _firestore
              .collection(FirestorePaths.users)
              .where(FieldPath.documentId, isEqualTo: toEmailOrId.trim())
              .limit(1)
              .get();

      // Fallback: direct doc get by id
      DocumentSnapshot<Map<String, dynamic>>? target;
      if (query.docs.isNotEmpty) {
        target = query.docs.first;
      } else if (!toEmailOrId.contains('@')) {
        final doc = await _firestore.doc(FirestorePaths.user(toEmailOrId.trim())).get();
        if (doc.exists) target = doc;
      }
      if (target == null || !target.exists) {
        throw const ServerException('User not found');
      }
      final toUserId = target.id;
      if (toUserId == fromUserId) {
        throw const ServerException('You cannot add yourself');
      }
      final toName = target.data()?['name'] as String? ?? 'Friend';

      final existing = await _firestore
          .doc(FirestorePaths.friendship(fromUserId, toUserId))
          .get();
      if (existing.exists) {
        throw const ServerException('Already friends');
      }

      final ref = _firestore.collection(FirestorePaths.friendRequests).doc();
      await ref.set({
        'fromUserId': fromUserId,
        'toUserId': toUserId,
        'fromName': fromName,
        'toName': toName,
        'status': FriendRequestStatus.pending.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await _firestore.collection(FirestorePaths.notifications(toUserId)).add({
        'title': 'Friend request',
        'body': '$fromName wants to be friends',
        'type': 'friend_request',
        'data': {'requestId': ref.id, 'fromUserId': fromUserId},
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to send friend request: $e');
    }
  }

  @override
  Future<void> acceptRequest(FriendRequestEntity request) async {
    try {
      await _firestore.doc(FirestorePaths.friendRequest(request.id)).update({
        'status': FriendRequestStatus.accepted.name,
      });
      final now = FieldValue.serverTimestamp();
      await _firestore.doc(FirestorePaths.friendship(request.toUserId, request.fromUserId)).set({
        'friendName': request.fromName ?? 'Friend',
        'since': now,
      });
      await _firestore.doc(FirestorePaths.friendship(request.fromUserId, request.toUserId)).set({
        'friendName': request.toName ?? 'Friend',
        'since': now,
      });
      await _firestore.collection(FirestorePaths.notifications(request.fromUserId)).add({
        'title': 'Friend request accepted',
        'body': '${request.toName ?? 'Someone'} accepted your friend request',
        'type': 'friend_accepted',
        'data': {'friendId': request.toUserId},
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw ServerException('Failed to accept request: $e');
    }
  }

  @override
  Future<void> rejectRequest(String requestId) async {
    await _firestore.doc(FirestorePaths.friendRequest(requestId)).update({
      'status': FriendRequestStatus.rejected.name,
    });
  }

  @override
  Future<void> removeFriend({
    required String userId,
    required String friendId,
  }) async {
    await _firestore.doc(FirestorePaths.friendship(userId, friendId)).delete();
    await _firestore.doc(FirestorePaths.friendship(friendId, userId)).delete();
  }
}
