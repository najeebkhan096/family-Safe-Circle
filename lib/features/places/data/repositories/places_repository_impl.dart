import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';
import 'package:familysafecircle/features/places/data/datasources/places_remote_datasource.dart';
import 'package:familysafecircle/features/places/domain/repositories/places_repository.dart';

class PlacesRepositoryImpl implements PlacesRepository {
  PlacesRepositoryImpl(this._remote);
  final PlacesRemoteDataSource _remote;

  @override
  ResultStream<List<SavedPlaceEntity>> watchPlaces(String circleId) =>
      guardResultStream(() => _remote.watchPlaces(circleId));

  @override
  ResultFuture<SavedPlaceEntity> createPlace(SavedPlaceEntity place) =>
      guardResult(() => _remote.savePlace(place));

  @override
  ResultFuture<SavedPlaceEntity> updatePlace(SavedPlaceEntity place) =>
      guardResult(() => _remote.savePlace(place));

  @override
  ResultFuture<void> deletePlace({required String circleId, required String placeId}) =>
      guardResult(() => _remote.deletePlace(circleId, placeId));
}
