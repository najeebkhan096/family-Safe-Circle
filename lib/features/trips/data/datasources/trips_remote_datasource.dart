import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/domain/entities.dart';

abstract interface class TripsRemoteDataSource {
  Stream<List<TripEntity>> watchTrips(String circleId);
  Future<TripEntity?> getTrip(String circleId, String tripId);
}

class TripsRemoteDataSourceImpl implements TripsRemoteDataSource {
  TripsRemoteDataSourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;
  final FirebaseFirestore _firestore;

  @override
  Stream<List<TripEntity>> watchTrips(String circleId) {
    return _firestore
        .collection(FirestorePaths.trips(circleId))
        .orderBy('startedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => _fromMap(circleId, d.id, d.data())).toList());
  }

  @override
  Future<TripEntity?> getTrip(String circleId, String tripId) async {
    final doc = await _firestore.doc(FirestorePaths.trip(circleId, tripId)).get();
    if (!doc.exists || doc.data() == null) return null;
    return _fromMap(circleId, doc.id, doc.data()!);
  }

  TripEntity _fromMap(String circleId, String id, Map<String, dynamic> data) {
    return TripEntity(
      id: id,
      circleId: circleId,
      memberId: data['memberId'] as String? ?? '',
      from: data['from'] as String? ?? '',
      to: data['to'] as String? ?? '',
      startedAt: (data['startedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endedAt: (data['endedAt'] as Timestamp?)?.toDate(),
      distanceKm: (data['distanceKm'] as num?)?.toDouble(),
      duration: data['durationMinutes'] != null
          ? Duration(minutes: (data['durationMinutes'] as num).toInt())
          : null,
      safetyScore: (data['safetyScore'] as num?)?.toInt(),
    );
  }
}
