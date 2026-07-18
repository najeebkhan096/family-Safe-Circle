import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';
import 'package:familysafecircle/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:familysafecircle/features/notifications/domain/repositories/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl(this._remote);
  final NotificationsRemoteDataSource _remote;

  @override
  ResultStream<List<AppNotificationEntity>> watchNotifications(String userId) =>
      guardResultStream(() => _remote.watchNotifications(userId));

  @override
  ResultFuture<void> markRead({
    required String userId,
    required String notificationId,
  }) =>
      guardResult(() => _remote.markRead(userId, notificationId));

  @override
  ResultFuture<void> markAllRead(String userId) =>
      guardResult(() => _remote.markAllRead(userId));

  @override
  ResultFuture<void> deleteNotification({
    required String userId,
    required String notificationId,
  }) =>
      guardResult(() => _remote.deleteNotification(userId, notificationId));

  @override
  ResultFuture<AppNotificationEntity> createNotification({
    required String userId,
    required String title,
    required String body,
    String? type,
    Map<String, String>? data,
  }) =>
      guardResult(
        () => _remote.createNotification(
          userId: userId,
          title: title,
          body: body,
          type: type,
          data: data,
        ),
      );

  @override
  ResultFuture<void> notifyCircleMembers({
    required String circleId,
    required String title,
    required String body,
    String? type,
    String? excludeUserId,
    Map<String, String>? data,
  }) =>
      guardResult(
        () => _remote.notifyCircleMembers(
          circleId: circleId,
          title: title,
          body: body,
          type: type,
          excludeUserId: excludeUserId,
          data: data,
        ),
      );
}
