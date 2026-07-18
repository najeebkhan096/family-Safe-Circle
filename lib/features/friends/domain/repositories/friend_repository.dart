import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';

abstract interface class FriendRepository {
  ResultStream<List<FriendshipEntity>> watchFriends(String userId);
  ResultStream<List<FriendRequestEntity>> watchIncomingRequests(String userId);
  ResultStream<List<FriendRequestEntity>> watchOutgoingRequests(String userId);
  ResultFuture<void> sendRequest({
    required String fromUserId,
    required String fromName,
    required String toEmailOrId,
  });
  ResultFuture<void> acceptRequest(FriendRequestEntity request);
  ResultFuture<void> rejectRequest(String requestId);
  ResultFuture<void> removeFriend({
    required String userId,
    required String friendId,
  });
}
