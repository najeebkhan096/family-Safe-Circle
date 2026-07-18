import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';
import 'package:familysafecircle/features/sos/data/datasources/sos_remote_datasource.dart';
import 'package:familysafecircle/features/sos/domain/repositories/sos_repository.dart';

class SosRepositoryImpl implements SosRepository {
  SosRepositoryImpl(this._remote);
  final SosRemoteDataSource _remote;

  @override
  ResultFuture<SosEvent> triggerSos({
    required String circleId,
    required String memberId,
    GeoPointEntity? location,
    String? message,
  }) =>
      guardResult(() => _remote.triggerSos(
            circleId: circleId,
            memberId: memberId,
            location: location,
            message: message,
          ));

  @override
  ResultFuture<void> resolveSos({
    required String circleId,
    required String sosId,
    required String resolvedBy,
  }) =>
      guardResult(() => _remote.resolveSos(
            circleId: circleId,
            sosId: sosId,
            resolvedBy: resolvedBy,
          ));

  @override
  ResultStream<List<SosEvent>> watchActiveSos(String circleId) =>
      guardResultStream(() => _remote.watchActiveSos(circleId));
}
