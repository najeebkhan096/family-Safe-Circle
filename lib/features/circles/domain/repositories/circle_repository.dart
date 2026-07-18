import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';

abstract interface class CircleRepository {
  ResultStream<List<CircleEntity>> watchUserCircles(List<String> circleIds);

  ResultFuture<CircleEntity> createCircle({
    required String name,
    required String ownerId,
    required String memberName,
    required CircleType type,
    String? imageUrl,
    String? colorKey,
  });

  ResultFuture<void> leaveCircle({
    required String circleId,
    required String userId,
  });

  ResultFuture<void> ensureCircleType(String circleId);
}
