import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class AuthSignInRequested extends AuthEvent {
  const AuthSignInRequested({required this.email, required this.password});
  final String email;
  final String password;
  @override
  List<Object?> get props => [email, password];
}

final class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.password,
  });
  final String name;
  final String email;
  final String password;
  @override
  List<Object?> get props => [name, email, password];
}

final class AuthGoogleSignInRequested extends AuthEvent {
  const AuthGoogleSignInRequested();
}

final class AuthAppleSignInRequested extends AuthEvent {
  const AuthAppleSignInRequested();
}

final class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

final class AuthDeleteAccountRequested extends AuthEvent {
  const AuthDeleteAccountRequested();
}

final class AuthPasswordResetRequested extends AuthEvent {
  const AuthPasswordResetRequested(this.email);
  final String email;
  @override
  List<Object?> get props => [email];
}

final class AuthProfileRefreshed extends AuthEvent {
  const AuthProfileRefreshed(this.user);
  final UserProfile user;
  @override
  List<Object?> get props => [user];
}

final class AuthSwitchCircleRequested extends AuthEvent {
  const AuthSwitchCircleRequested(this.circleId);
  final String circleId;
  @override
  List<Object?> get props => [circleId];
}

/// Internal: auth repository stream → bloc.
final class AuthSessionChanged extends AuthEvent {
  const AuthSessionChanged(this.user);
  final UserProfile? user;
  @override
  List<Object?> get props => [user];
}

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user, {this.needsProfileSetup = false});
  final UserProfile user;
  final bool needsProfileSetup;
  @override
  List<Object?> get props => [user, needsProfileSetup];
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({this.onboardingComplete = false});
  final bool onboardingComplete;
  @override
  List<Object?> get props => [onboardingComplete];
}

final class AuthFailureState extends AuthState {
  const AuthFailureState(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

final class AuthPasswordResetSent extends AuthState {
  const AuthPasswordResetSent();
}
