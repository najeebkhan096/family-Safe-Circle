import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/exceptions.dart';
import 'package:geolocator/geolocator.dart';

abstract interface class LocationRemoteDataSource {
  Future<GeoPointEntity> getCurrentLocation();
  Future<void> updateMemberLocation({
    required String circleId,
    required String userId,
    required GeoPointEntity location,
    int? battery,
    bool? charging,
    int? speedKmh,
    String? place,
    MemberStatus? status,
  });
}

class LocationRemoteDataSourceImpl implements LocationRemoteDataSource {
  LocationRemoteDataSourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<GeoPointEntity> getCurrentLocation() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      final requested = await Geolocator.requestPermission();
      if (requested == LocationPermission.denied ||
          requested == LocationPermission.deniedForever) {
        throw const PermissionException('Location permission denied');
      }
    }
    final pos = await Geolocator.getCurrentPosition();
    return GeoPointEntity(
      lat: pos.latitude,
      lng: pos.longitude,
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<void> updateMemberLocation({
    required String circleId,
    required String userId,
    required GeoPointEntity location,
    int? battery,
    bool? charging,
    int? speedKmh,
    String? place,
    MemberStatus? status,
  }) async {
    try {
      await _firestore.doc(FirestorePaths.member(circleId, userId)).set({
        'latitude': location.lat,
        'longitude': location.lng,
        'lastSeen': FieldValue.serverTimestamp(),
        'battery': ?battery,
        'charging': ?charging,
        'speedKmh': ?speedKmh,
        'place': ?place,
        'status': ?status?.name,
      }, SetOptions(merge: true));
      await _firestore.doc(FirestorePaths.location(circleId, userId)).set({
        'lat': location.lat,
        'lng': location.lng,
        'timestamp': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await _firestore
          .collection(FirestorePaths.locationPoints(circleId, userId))
          .add({
        'lat': location.lat,
        'lng': location.lng,
        'place': place,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw ServerException('Failed to update location: $e');
    }
  }
}
