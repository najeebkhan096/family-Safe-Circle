import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';

abstract interface class LocationRepository {
  ResultFuture<GeoPointEntity> getCurrentLocation();
  ResultFuture<void> updateMemberLocation({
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
