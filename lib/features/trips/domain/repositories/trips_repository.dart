import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';

abstract interface class TripsRepository {
  ResultStream<List<TripEntity>> watchTrips(String circleId);
  ResultFuture<TripEntity?> getTrip({required String circleId, required String tripId});
}
