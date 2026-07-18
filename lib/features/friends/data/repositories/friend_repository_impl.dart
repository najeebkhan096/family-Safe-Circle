import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';
import 'package:familysafecircle/features/friends/data/datasources/friend_remote_datasource.dart';
import 'package:familysafecircle/features/friends/domain/repositories/friend_repository.dart';

class FriendRepositoryImpl implements FriendRepository {
  FriendRepositoryImpl(this._remote);
  final FriendRemoteDataSource _remote;

  @override
  ResultStream<List<FriendshipEntity>> watchFriends(String userId) =>
      guardResultStream(() => _remote.watchFriends(userId));

  @override
  ResultStream<List<FriendRequestEntity>> watchIncomingRequests(String userId) =>
      guardResultStream(() => _remote.watchIncomingRequests(userId));

  @override
  ResultStream<List<FriendRequestEntity>> watchOutgoingRequests(String userId) =>
      guardResultStream(() => _remote.watchOutgoingRequests(userId));

  @override
  ResultFuture<void> sendRequest({
    required String fromUserId,
    required String fromName,
    required String toEmailOrId,
  }) =>
      guardResult(
        () => _remote.sendRequest(
          fromUserId: fromUserId,
          fromName: fromName,
          toEmailOrId: toEmailOrId,
        ),
      );

  @override
  ResultFuture<void> acceptRequest(FriendRequestEntity request) =>
      guardResult(() => _remote.acceptRequest(request));

  @override
  ResultFuture<void> rejectRequest(String requestId) =>
      guardResult(() => _remote.rejectRequest(requestId));

  @override
  ResultFuture<void> removeFriend({
    required String userId,
    required String friendId,
  }) =>
      guardResult(
        () => _remote.removeFriend(userId: userId, friendId: friendId),
      );
}
