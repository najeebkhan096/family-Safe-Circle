import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';

abstract interface class FamilyRepository {
  ResultStream<List<FamilyMember>> watchMembers(String circleId);
  ResultFuture<CircleEntity?> getCircle(String circleId);
  ResultFuture<CircleEntity> createCircle({
    required String name,
    required String ownerId,
    required String memberName,
    UserRole role = UserRole.parent,
    CircleType type = CircleType.family,
    String? imageUrl,
    String? colorKey,
  });
  ResultFuture<CircleEntity> joinCircleByCode({
    required String code,
    required String userId,
    required String memberName,
    UserRole role = UserRole.family,
  });
  ResultFuture<String> getInviteCode(String circleId);
  ResultFuture<void> updateSharingMode({
    required String circleId,
    required String userId,
    required SharingMode mode,
  });
}
