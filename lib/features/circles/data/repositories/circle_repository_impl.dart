import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';
import 'package:familysafecircle/features/circles/data/datasources/circle_remote_datasource.dart';
import 'package:familysafecircle/features/circles/domain/repositories/circle_repository.dart';

class CircleRepositoryImpl implements CircleRepository {
  CircleRepositoryImpl(this._remote);
  final CircleRemoteDataSource _remote;

  @override
  ResultStream<List<CircleEntity>> watchUserCircles(List<String> circleIds) =>
      guardResultStream(() => _remote.watchUserCircles(circleIds));

  @override
  ResultFuture<CircleEntity> createCircle({
    required String name,
    required String ownerId,
    required String memberName,
    required CircleType type,
    String? imageUrl,
    String? colorKey,
  }) =>
      guardResult(
        () => _remote.createCircle(
          name: name,
          ownerId: ownerId,
          memberName: memberName,
          type: type,
          imageUrl: imageUrl,
          colorKey: colorKey,
        ),
      );

  @override
  ResultFuture<void> leaveCircle({
    required String circleId,
    required String userId,
  }) =>
      guardResult(
        () => _remote.leaveCircle(circleId: circleId, userId: userId),
      );

  @override
  ResultFuture<void> ensureCircleType(String circleId) =>
      guardResult(() => _remote.ensureCircleType(circleId));
}
