import 'package:familysafecircle/features/location_history/domain/entities/location_point.dart';
import 'package:familysafecircle/core/utils/result.dart';

abstract interface class LocationHistoryRepository {
  ResultFuture<List<LocationPoint>> getHistory({
    required String circleId,
    required String memberId,
    required DateTime day,
  });
}
