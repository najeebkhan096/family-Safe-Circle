import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';

abstract interface class SosRepository {
  ResultFuture<SosEvent> triggerSos({
    required String circleId,
    required String memberId,
    GeoPointEntity? location,
    String? message,
  });
  ResultFuture<void> resolveSos({
    required String circleId,
    required String sosId,
    required String resolvedBy,
  });
  ResultStream<List<SosEvent>> watchActiveSos(String circleId);
}
