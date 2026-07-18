import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/exceptions.dart';

abstract interface class PlacesRemoteDataSource {
  Stream<List<SavedPlaceEntity>> watchPlaces(String circleId);
  Future<SavedPlaceEntity> savePlace(SavedPlaceEntity place);
  Future<void> deletePlace(String circleId, String placeId);
}

class PlacesRemoteDataSourceImpl implements PlacesRemoteDataSource {
  PlacesRemoteDataSourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;
  final FirebaseFirestore _firestore;

  @override
  Stream<List<SavedPlaceEntity>> watchPlaces(String circleId) {
    return _firestore.collection(FirestorePaths.places(circleId)).snapshots().map(
          (snap) => snap.docs.map((d) => _fromMap(circleId, d.id, d.data())).toList(),
        );
  }

  @override
  Future<SavedPlaceEntity> savePlace(SavedPlaceEntity place) async {
    try {
      final id = place.id.isEmpty
          ? _firestore.collection(FirestorePaths.places(place.circleId)).doc().id
          : place.id;
      final entity = SavedPlaceEntity(
        id: id,
        circleId: place.circleId,
        name: place.name,
        address: place.address,
        location: place.location,
        radiusMeters: place.radiusMeters,
        iconKey: place.iconKey,
        colorKey: place.colorKey,
        notifyOnArrive: place.notifyOnArrive,
        notifyOnLeave: place.notifyOnLeave,
        createdAt: place.createdAt ?? DateTime.now(),
      );
      await _firestore.doc(FirestorePaths.place(place.circleId, id)).set({
        'name': entity.name,
        'address': entity.address,
        'lat': entity.location.lat,
        'lng': entity.location.lng,
        'radiusMeters': entity.radiusMeters,
        'notifyOnArrive': entity.notifyOnArrive,
        'notifyOnLeave': entity.notifyOnLeave,
        if (entity.iconKey != null) 'iconKey': entity.iconKey,
        if (entity.colorKey != null) 'colorKey': entity.colorKey,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return entity;
    } catch (e) {
      throw ServerException('Failed to save place: $e');
    }
  }

  @override
  Future<void> deletePlace(String circleId, String placeId) async {
    await _firestore.doc(FirestorePaths.place(circleId, placeId)).delete();
  }

  SavedPlaceEntity _fromMap(String circleId, String id, Map<String, dynamic> data) {
    return SavedPlaceEntity(
      id: id,
      circleId: circleId,
      name: data['name'] as String? ?? '',
      address: data['address'] as String? ?? '',
      location: GeoPointEntity(
        lat: (data['lat'] as num?)?.toDouble() ?? 0,
        lng: (data['lng'] as num?)?.toDouble() ?? 0,
      ),
      radiusMeters: (data['radiusMeters'] as num?)?.toDouble() ?? 150,
      iconKey: data['iconKey'] as String?,
      colorKey: data['colorKey'] as String?,
      notifyOnArrive: data['notifyOnArrive'] as bool? ?? true,
      notifyOnLeave: data['notifyOnLeave'] as bool? ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
