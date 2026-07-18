import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';

abstract interface class NotificationsRepository {
  ResultStream<List<AppNotificationEntity>> watchNotifications(String userId);

  ResultFuture<void> markRead({
    required String userId,
    required String notificationId,
  });

  ResultFuture<void> markAllRead(String userId);

  ResultFuture<void> deleteNotification({
    required String userId,
    required String notificationId,
  });

  ResultFuture<AppNotificationEntity> createNotification({
    required String userId,
    required String title,
    required String body,
    String? type,
    Map<String, String>? data,
  });

  ResultFuture<void> notifyCircleMembers({
    required String circleId,
    required String title,
    required String body,
    String? type,
    String? excludeUserId,
    Map<String, String>? data,
  });
}
