import 'dart:async';

import 'package:familysafecircle/core/di/injection.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:familysafecircle/features/auth/domain/repositories/auth_repository.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_event.dart';
import 'package:familysafecircle/features/notifications/data/notification_service.dart';
import 'package:familysafecircle/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'auth_event.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthSessionChanged>(_onUserChanged);
    on<AuthSignInRequested>(_onSignIn);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthGoogleSignInRequested>(_onGoogle);
    on<AuthAppleSignInRequested>(_onApple);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthDeleteAccountRequested>(_onDeleteAccount);
    on<AuthPasswordResetRequested>(_onReset);
    on<AuthProfileRefreshed>(_onProfileRefreshed);
    on<AuthSwitchCircleRequested>(_onSwitchCircle);
  }

  final AuthRepository _repository;
  StreamSubscription<UserProfile?>? _sub;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    await _sub?.cancel();
    _sub = _repository.watchAuthState().listen((user) {
      add(AuthSessionChanged(user));
    });

    final current = _repository.currentUser;
    if (current != null) {
      add(AuthSessionChanged(current));
    } else {
      add(const AuthSessionChanged(null));
    }
  }

  void _onUserChanged(AuthSessionChanged event, Emitter<AuthState> emit) {
    final onboardingComplete = _onboardingFlag;
    final user = event.user;
    if (user == null) {
      emit(AuthUnauthenticated(onboardingComplete: onboardingComplete));
      unawaited(_stopNotifications());
      return;
    }

    var resolved = user;
    final current = state;
    if (current is AuthAuthenticated &&
        current.user.id == user.id &&
        user.activeCircleId == null &&
        current.user.activeCircleId != null) {
      resolved = UserProfile(
        id: user.id,
        name: user.name.isEmpty ? current.user.name : user.name,
        email: user.email.isEmpty ? current.user.email : user.email,
        role: user.role,
        avatarUrl: user.avatarUrl ?? current.user.avatarUrl,
        phoneNumber: user.phoneNumber ?? current.user.phoneNumber,
        activeCircleId: current.user.activeCircleId,
        circleIds: user.circleIds.isNotEmpty
            ? user.circleIds
            : current.user.circleIds,
        subscriptionTier: user.subscriptionTier,
        createdAt: user.createdAt ?? current.user.createdAt,
      );
    }

    final needsSetup =
        resolved.name.trim().isEmpty || resolved.activeCircleId == null;
    emit(AuthAuthenticated(resolved, needsProfileSetup: needsSetup));
    _startNotifications(resolved);
  }

  Future<void> _onSignIn(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _repository.signInWithEmail(
      email: event.email,
      password: event.password,
    );
    result.fold(
      (f) => emit(AuthFailureState(f.message ?? 'Sign in failed')),
      (user) {
        emit(
          AuthAuthenticated(
            user,
            needsProfileSetup:
                user.name.trim().isEmpty || user.activeCircleId == null,
          ),
        );
        _startNotifications(user);
      },
    );
  }

  Future<void> _onRegister(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _repository.registerWithEmail(
      name: event.name,
      email: event.email,
      password: event.password,
    );
    result.fold(
      (f) => emit(AuthFailureState(f.message ?? 'Registration failed')),
      (user) {
        emit(AuthAuthenticated(user, needsProfileSetup: true));
        _startNotifications(user);
      },
    );
  }

  Future<void> _onGoogle(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _repository.signInWithGoogle();
    result.fold(
      (f) => emit(AuthFailureState(f.message ?? 'Google sign in failed')),
      (user) {
        emit(
          AuthAuthenticated(
            user,
            needsProfileSetup:
                user.name.trim().isEmpty || user.activeCircleId == null,
          ),
        );
        _startNotifications(user);
      },
    );
  }

  Future<void> _onApple(
    AuthAppleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _repository.signInWithApple();
    result.fold(
      (f) => emit(AuthFailureState(f.message ?? 'Apple sign in failed')),
      (user) {
        emit(
          AuthAuthenticated(
            user,
            needsProfileSetup:
                user.name.trim().isEmpty || user.activeCircleId == null,
          ),
        );
        _startNotifications(user);
      },
    );
  }

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _stopNotifications();
    await _repository.signOut();
    emit(AuthUnauthenticated(onboardingComplete: _onboardingFlag));
  }

  Future<void> _onDeleteAccount(
    AuthDeleteAccountRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await _stopNotifications();
    final result = await _repository.deleteAccount();
    result.fold(
      (f) => emit(AuthFailureState(f.message ?? 'Failed to delete account')),
      (_) => emit(AuthUnauthenticated(onboardingComplete: _onboardingFlag)),
    );
  }

  Future<void> _onReset(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final result = await _repository.sendPasswordResetEmail(event.email);
    result.fold(
      (f) => emit(AuthFailureState(f.message ?? 'Reset failed')),
      (_) => emit(const AuthPasswordResetSent()),
    );
  }

  void _onProfileRefreshed(
    AuthProfileRefreshed event,
    Emitter<AuthState> emit,
  ) {
    final needsSetup =
        event.user.name.trim().isEmpty || event.user.activeCircleId == null;
    emit(AuthAuthenticated(event.user, needsProfileSetup: needsSetup));
    _startNotifications(event.user);
  }

  Future<void> _onSwitchCircle(
    AuthSwitchCircleRequested event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! AuthAuthenticated) return;

    // Optimistic update so UI reacts immediately.
    final optimistic = UserProfile(
      id: current.user.id,
      name: current.user.name,
      email: current.user.email,
      role: current.user.role,
      avatarUrl: current.user.avatarUrl,
      phoneNumber: current.user.phoneNumber,
      activeCircleId: event.circleId,
      circleIds: current.user.effectiveCircleIds.contains(event.circleId)
          ? current.user.effectiveCircleIds
          : [...current.user.effectiveCircleIds, event.circleId],
      subscriptionTier: current.user.subscriptionTier,
      createdAt: current.user.createdAt,
    );
    emit(AuthAuthenticated(optimistic, needsProfileSetup: false));

    final result = await _repository.setActiveCircle(event.circleId);
    result.fold(
      (f) {
        // Stay signed in; revert optimistic active circle.
        emit(AuthAuthenticated(current.user, needsProfileSetup: false));
      },
      (_) {
        final user = _repository.currentUser ?? optimistic;
        emit(AuthAuthenticated(user, needsProfileSetup: false));
      },
    );
  }

  void _startNotifications(UserProfile user) {
    if (!sl.isRegistered<NotificationService>()) return;
    unawaited(sl<NotificationService>().startForUser(user.id));
    if (sl.isRegistered<NotificationsBloc>()) {
      sl<NotificationsBloc>().add(NotificationsWatchStarted(user.id));
    }
  }

  Future<void> _stopNotifications() async {
    if (sl.isRegistered<NotificationService>()) {
      await sl<NotificationService>().stop();
    }
  }

  bool get _onboardingFlag {
    final repo = _repository;
    return repo is AuthRepositoryImpl ? repo.localOnboardingComplete : false;
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
