import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';
import 'package:familysafecircle/features/map/data/datasources/location_remote_datasource.dart';
import 'package:familysafecircle/features/map/domain/repositories/location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  LocationRepositoryImpl(this._remote);
  final LocationRemoteDataSource _remote;

  @override
  ResultFuture<GeoPointEntity> getCurrentLocation() =>
      guardResult(_remote.getCurrentLocation);

  @override
  ResultFuture<void> updateMemberLocation({
    required String circleId,
    required String userId,
    required GeoPointEntity location,
    int? battery,
    bool? charging,
    int? speedKmh,
    String? place,
    MemberStatus? status,
  }) =>
      guardResult(() => _remote.updateMemberLocation(
            circleId: circleId,
            userId: userId,
            location: location,
            battery: battery,
            charging: charging,
            speedKmh: speedKmh,
            place: place,
            status: status,
          ));
}
