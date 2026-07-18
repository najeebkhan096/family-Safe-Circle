import 'package:permission_handler/permission_handler.dart';

/// Centralizes runtime permission requests so features do not depend directly
/// on the permission plugin.
class PermissionService {
  const PermissionService();

  Future<PermissionStatus> requestLocation() => Permission.location.request();

  Future<PermissionStatus> requestNotification() =>
      Permission.notification.request();

  Future<PermissionStatus> requestActivity() =>
      Permission.activityRecognition.request();

  Future<PermissionStatus> checkLocation() => Permission.location.status;

  Future<bool> openSettings() => openAppSettings();
}
