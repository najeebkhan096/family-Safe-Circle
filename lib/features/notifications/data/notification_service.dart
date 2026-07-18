import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:familysafecircle/core/permissions/permission_service.dart';
import 'package:familysafecircle/features/notifications/data/fcm_token_helper.dart';
import 'package:familysafecircle/features/notifications/domain/repositories/notifications_repository.dart';

/// Handles FCM permission/token sync and maps remote messages into the
/// in-app notifications feed (client-first until Cloud Functions push exists).
class NotificationService {
  NotificationService({
    required FirebaseMessaging messaging,
    required FcmTokenHelper tokenHelper,
    required NotificationsRepository notificationsRepository,
    required PermissionService permissionService,
  })  : _messaging = messaging,
        _tokenHelper = tokenHelper,
        _notifications = notificationsRepository,
        _permissions = permissionService;

  final FirebaseMessaging _messaging;
  final FcmTokenHelper _tokenHelper;
  final NotificationsRepository _notifications;
  final PermissionService _permissions;

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  String? _activeUserId;
  bool _handlersBound = false;

  Future<void> startForUser(String userId) async {
    _activeUserId = userId;
    try {
      await _permissions.requestNotification();
      await _messaging.requestPermission(alert: true, badge: true, sound: true);
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
    }
    // Token sync is best-effort — must not crash auth / profile flows on iOS.
    await _tokenHelper.syncToken(userId);
    _bindHandlers();
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = _messaging.onTokenRefresh.listen((_) {
      final id = _activeUserId;
      if (id != null) {
        // ignore: discarded_futures
        _tokenHelper.syncToken(id);
      }
    });
  }

  void _bindHandlers() {
    if (_handlersBound) return;
    _handlersBound = true;

    _foregroundSub = FirebaseMessaging.onMessage.listen((message) async {
      final userId = _activeUserId;
      if (userId == null) return;
      final title = message.notification?.title ??
          message.data['title'] ??
          'FamilySafeCircle';
      final body =
          message.notification?.body ?? message.data['body'] ?? '';
      await _notifications.createNotification(
        userId: userId,
        title: title,
        body: body,
        type: message.data['type'],
        data: message.data.map((k, v) => MapEntry(k, v.toString())),
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('Notification opened: ${message.data}');
    });
  }

  Future<void> stop() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    await _foregroundSub?.cancel();
    _foregroundSub = null;
    _activeUserId = null;
  }
}

/// Background isolate entry — required by firebase_messaging.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Background FCM: ${message.messageId}');
}
