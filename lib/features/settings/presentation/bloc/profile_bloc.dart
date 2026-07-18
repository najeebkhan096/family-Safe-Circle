import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:familysafecircle/features/auth/domain/repositories/auth_repository.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

final class ProfileUpdateRequested extends ProfileEvent {
  const ProfileUpdateRequested({required this.name, required this.role, this.phoneNumber});
  final String name;
  final UserRole role;
  final String? phoneNumber;
  @override
  List<Object?> get props => [name, role, phoneNumber];
}

sealed class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileUpdated extends ProfileState {
  const ProfileUpdated(this.user);
  final UserProfile user;
  @override
  List<Object?> get props => [user];
}

final class ProfileFailure extends ProfileState {
  const ProfileFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._authRepository) : super(const ProfileInitial()) {
    on<ProfileUpdateRequested>(_onUpdate);
  }

  final AuthRepository _authRepository;

  Future<void> _onUpdate(ProfileUpdateRequested event, Emitter<ProfileState> emit) async {
    emit(const ProfileLoading());
    final result = await _authRepository.createProfile(
      name: event.name,
      role: event.role,
      phoneNumber: event.phoneNumber,
    );
    result.fold(
      (f) => emit(ProfileFailure(f.message ?? 'Update failed')),
      (user) => emit(ProfileUpdated(user)),
    );
  }
}
