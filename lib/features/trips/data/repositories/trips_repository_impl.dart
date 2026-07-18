import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';
import 'package:familysafecircle/features/trips/data/datasources/trips_remote_datasource.dart';
import 'package:familysafecircle/features/trips/domain/repositories/trips_repository.dart';

class TripsRepositoryImpl implements TripsRepository {
  TripsRepositoryImpl(this._remote);
  final TripsRemoteDataSource _remote;

  @override
  ResultStream<List<TripEntity>> watchTrips(String circleId) =>
      guardResultStream(() => _remote.watchTrips(circleId));

  @override
  ResultFuture<TripEntity?> getTrip({required String circleId, required String tripId}) =>
      guardResult(() => _remote.getTrip(circleId, tripId));
}
