import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';

abstract interface class PermissionRepository {
  ResultStream<List<CirclePermissionEntity>> watchPermissions(String userId);
  ResultFuture<List<CirclePermissionEntity>> getPermissions(String userId);
  ResultFuture<void> setPermission(CirclePermissionEntity permission);
}
