import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/features/auth/domain/repositories/auth_repository.dart';
import 'package:familysafecircle/features/family/domain/repositories/family_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class ProfileSetupEvent extends Equatable {
  const ProfileSetupEvent();
  @override
  List<Object?> get props => [];
}

final class ProfileSetupSubmitted extends ProfileSetupEvent {
  const ProfileSetupSubmitted({
    required this.name,
    required this.role,
    this.phoneNumber,
    this.circleName,
    this.inviteCode,
  });
  final String name;
  final UserRole role;
  final String? phoneNumber;
  final String? circleName;
  final String? inviteCode;
  @override
  List<Object?> get props => [name, role, phoneNumber, circleName, inviteCode];
}

sealed class ProfileSetupState extends Equatable {
  const ProfileSetupState();
  @override
  List<Object?> get props => [];
}

final class ProfileSetupInitial extends ProfileSetupState {
  const ProfileSetupInitial();
}

final class ProfileSetupLoading extends ProfileSetupState {
  const ProfileSetupLoading();
}

final class ProfileSetupSuccess extends ProfileSetupState {
  const ProfileSetupSuccess(this.user);
  final UserProfile user;
  @override
  List<Object?> get props => [user];
}

final class ProfileSetupFailure extends ProfileSetupState {
  const ProfileSetupFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class ProfileSetupBloc extends Bloc<ProfileSetupEvent, ProfileSetupState> {
  ProfileSetupBloc(this._authRepository, this._familyRepository)
      : super(const ProfileSetupInitial()) {
    on<ProfileSetupSubmitted>(_onSubmitted);
  }

  final AuthRepository _authRepository;
  final FamilyRepository _familyRepository;

  Future<void> _onSubmitted(
    ProfileSetupSubmitted event,
    Emitter<ProfileSetupState> emit,
  ) async {
    if (event.name.trim().length < 2) {
      emit(const ProfileSetupFailure('Enter your full name'));
      return;
    }
    final creating = event.inviteCode == null || event.inviteCode!.trim().isEmpty;
    if (creating && (event.circleName == null || event.circleName!.trim().isEmpty)) {
      emit(const ProfileSetupFailure('Enter a circle name or an invite code'));
      return;
    }

    emit(const ProfileSetupLoading());
    final profileResult = await _authRepository.createProfile(
      name: event.name,
      role: event.role,
      phoneNumber: event.phoneNumber,
    );

    await profileResult.fold(
      (f) async => emit(ProfileSetupFailure(f.message ?? 'Profile setup failed')),
      (user) async {
        final circleResult = creating
            ? await _familyRepository.createCircle(
                name: event.circleName!.trim(),
                ownerId: user.id,
                memberName: user.name,
                role: event.role,
              )
            : await _familyRepository.joinCircleByCode(
                code: event.inviteCode!.trim(),
                userId: user.id,
                memberName: user.name,
                role: event.role,
              );

        circleResult.fold(
          (f) => emit(ProfileSetupFailure(f.message ?? 'Circle setup failed')),
          (circle) => emit(
            ProfileSetupSuccess(
              UserProfile(
                id: user.id,
                name: user.name,
                email: user.email,
                role: user.role,
                phoneNumber: user.phoneNumber,
                avatarUrl: user.avatarUrl,
                activeCircleId: circle.id,
                circleIds: [...user.effectiveCircleIds, circle.id]
                    .toSet()
                    .toList(),
                subscriptionTier: user.subscriptionTier,
                createdAt: user.createdAt,
              ),
            ),
          ),
        );
      },
    );
  }
}
