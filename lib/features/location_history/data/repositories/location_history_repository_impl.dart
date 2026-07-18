import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/exceptions.dart';
import 'package:familysafecircle/core/utils/result.dart';
import 'package:familysafecircle/features/location_history/domain/entities/location_point.dart';
import 'package:familysafecircle/features/location_history/domain/repositories/location_history_repository.dart';

class LocationHistoryRepositoryImpl implements LocationHistoryRepository {
  LocationHistoryRepositoryImpl(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  ResultFuture<List<LocationPoint>> getHistory({
    required String circleId,
    required String memberId,
    required DateTime day,
  }) =>
      guardResult(() async {
        final start = DateTime(day.year, day.month, day.day);
        final end = start.add(const Duration(days: 1));
        try {
          final snap = await _firestore
              .collection(FirestorePaths.locationPoints(circleId, memberId))
              .where(
                'timestamp',
                isGreaterThanOrEqualTo: Timestamp.fromDate(start),
              )
              .where('timestamp', isLessThan: Timestamp.fromDate(end))
              .orderBy('timestamp')
              .get();
          return snap.docs.map((d) {
            final data = d.data();
            return LocationPoint(
              id: d.id,
              location: GeoPointEntity(
                lat: (data['lat'] as num?)?.toDouble() ?? 0,
                lng: (data['lng'] as num?)?.toDouble() ?? 0,
                timestamp: (data['timestamp'] as Timestamp?)?.toDate(),
              ),
              place: data['place'] as String?,
            );
          }).toList();
        } catch (e) {
          throw ServerException('Failed to load location history: $e');
        }
      });
}
