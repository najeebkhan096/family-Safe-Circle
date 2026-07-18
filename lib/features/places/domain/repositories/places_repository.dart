import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';

abstract interface class PlacesRepository {
  ResultStream<List<SavedPlaceEntity>> watchPlaces(String circleId);
  ResultFuture<SavedPlaceEntity> createPlace(SavedPlaceEntity place);
  ResultFuture<SavedPlaceEntity> updatePlace(SavedPlaceEntity place);
  ResultFuture<void> deletePlace({required String circleId, required String placeId});
}
