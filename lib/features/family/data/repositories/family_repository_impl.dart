import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';
import 'package:familysafecircle/features/family/data/datasources/family_remote_datasource.dart';
import 'package:familysafecircle/features/family/domain/repositories/family_repository.dart';

class FamilyRepositoryImpl implements FamilyRepository {
  FamilyRepositoryImpl(this._remote);
  final FamilyRemoteDataSource _remote;

  @override
  ResultStream<List<FamilyMember>> watchMembers(String circleId) =>
      guardResultStream(() => _remote.watchMembers(circleId));

  @override
  ResultFuture<CircleEntity?> getCircle(String circleId) =>
      guardResult(() => _remote.getCircle(circleId));

  @override
  ResultFuture<CircleEntity> createCircle({
    required String name,
    required String ownerId,
    required String memberName,
    UserRole role = UserRole.parent,
    CircleType type = CircleType.family,
    String? imageUrl,
    String? colorKey,
  }) =>
      guardResult(
        () => _remote.createCircle(
          name: name,
          ownerId: ownerId,
          memberName: memberName,
          role: role,
          type: type,
          imageUrl: imageUrl,
          colorKey: colorKey,
        ),
      );

  @override
  ResultFuture<CircleEntity> joinCircleByCode({
    required String code,
    required String userId,
    required String memberName,
    UserRole role = UserRole.family,
  }) =>
      guardResult(
        () => _remote.joinCircleByCode(
          code: code,
          userId: userId,
          memberName: memberName,
          role: role,
        ),
      );

  @override
  ResultFuture<String> getInviteCode(String circleId) =>
      guardResult(() => _remote.getInviteCode(circleId));

  @override
  ResultFuture<void> updateSharingMode({
    required String circleId,
    required String userId,
    required SharingMode mode,
  }) =>
      guardResult(
        () => _remote.updateSharingMode(
          circleId: circleId,
          userId: userId,
          mode: mode,
        ),
      );
}
