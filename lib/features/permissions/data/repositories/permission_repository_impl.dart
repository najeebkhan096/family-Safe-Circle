import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';
import 'package:familysafecircle/features/permissions/data/datasources/circle_permission_remote_datasource.dart';
import 'package:familysafecircle/features/permissions/domain/repositories/permission_repository.dart';

class PermissionRepositoryImpl implements PermissionRepository {
  PermissionRepositoryImpl(this._remote);
  final CirclePermissionRemoteDataSource _remote;

  @override
  ResultStream<List<CirclePermissionEntity>> watchPermissions(String userId) =>
      guardResultStream(() => _remote.watchPermissions(userId));

  @override
  ResultFuture<List<CirclePermissionEntity>> getPermissions(String userId) =>
      guardResult(() => _remote.getPermissions(userId));

  @override
  ResultFuture<void> setPermission(CirclePermissionEntity permission) =>
      guardResult(() => _remote.setPermission(permission));
}
