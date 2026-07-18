import 'dart:async';

import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/exceptions.dart';
import 'package:familysafecircle/core/utils/result.dart';
import 'package:familysafecircle/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:familysafecircle/features/auth/data/datasources/user_remote_datasource.dart';
import 'package:familysafecircle/features/auth/domain/repositories/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource authRemote,
    required UserRemoteDataSource userRemote,
    required SharedPreferences preferences,
  })  : _authRemote = authRemote,
        _userRemote = userRemote,
        _preferences = preferences {
    _authSub = _authRemote.authStateChanges().listen(_onAuthChanged);
  }

  static const _onboardingKey = 'onboarding_complete_local';

  final AuthRemoteDataSource _authRemote;
  final UserRemoteDataSource _userRemote;
  final SharedPreferences _preferences;
  final _controller = StreamController<UserProfile?>.broadcast();

  UserProfile? _cachedUser;
  StreamSubscription<dynamic>? _authSub;
  StreamSubscription<UserProfile?>? _userSub;

  @override
  UserProfile? get currentUser => _cachedUser;

  @override
  Stream<UserProfile?> watchAuthState() => _controller.stream;

  Future<void> _onAuthChanged(dynamic firebaseUser) async {
    await _userSub?.cancel();
    if (firebaseUser == null) {
      _cachedUser = null;
      _controller.add(null);
      return;
    }
    final uid = firebaseUser.uid as String;
    _userSub = _userRemote.watchUser(uid).listen((profile) {
      _cachedUser = profile;
      _controller.add(profile);
    });
  }

  @override
  ResultFuture<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) =>
      guardResult(() async {
        final cred = await _authRemote.signInWithEmail(email, password);
        final profile = await _ensureProfile(cred.user!);
        return profile;
      });

  @override
  ResultFuture<UserProfile> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) =>
      guardResult(() async {
        final cred = await _authRemote.registerWithEmail(email, password);
        final profile = UserProfile(
          id: cred.user!.uid,
          name: name.trim(),
          email: email.trim(),
          role: UserRole.family,
        );
        return _userRemote.upsertUser(profile);
      });

  @override
  ResultFuture<UserProfile> signInWithGoogle() => guardResult(() async {
        final cred = await _authRemote.signInWithGoogle();
        return _ensureProfile(cred.user!);
      });

  @override
  ResultFuture<UserProfile> signInWithApple() => guardResult(() async {
        final cred = await _authRemote.signInWithApple();
        return _ensureProfile(cred.user!);
      });

  @override
  ResultFuture<void> sendPasswordResetEmail(String email) =>
      guardResult(() => _authRemote.sendPasswordResetEmail(email));

  @override
  ResultFuture<void> verifyPhoneOtp({
    required String phoneNumber,
    required String otp,
  }) =>
      guardResult(() async {
        // TODO: Wire Firebase Phone Auth verification flow.
        if (otp.length < 4) {
          throw const AuthException('Invalid verification code');
        }
      });

  @override
  ResultFuture<void> signOut() => guardResult(_authRemote.signOut);

  @override
  ResultFuture<void> deleteAccount() => guardResult(() async {
        final uid = _authRemote.currentFirebaseUser?.uid;
        if (uid == null) throw const AuthException('Not signed in');
        await _userRemote.deleteUser(uid);
        await _authRemote.deleteAccount();
        _cachedUser = null;
        _controller.add(null);
      });

  @override
  ResultFuture<UserProfile> createProfile({
    required String name,
    required UserRole role,
    String? phoneNumber,
    String? avatarUrl,
  }) =>
      guardResult(() async {
        final uid = _authRemote.currentFirebaseUser?.uid;
        if (uid == null) throw const AuthException('Not signed in');
        final existing = await _userRemote.getUser(uid);
        final profile = UserProfile(
          id: uid,
          name: name.trim(),
          email: existing?.email ??
              _authRemote.currentFirebaseUser?.email ??
              '',
          role: role,
          phoneNumber: phoneNumber,
          avatarUrl: avatarUrl,
          activeCircleId: existing?.activeCircleId,
          subscriptionTier: existing?.subscriptionTier ?? SubscriptionTier.free,
          createdAt: existing?.createdAt,
        );
        return _userRemote.upsertUser(profile);
      });

  @override
  ResultFuture<void> completeOnboarding() => guardResult(() async {
        await _preferences.setBool(_onboardingKey, true);
        final uid = _authRemote.currentFirebaseUser?.uid;
        if (uid != null) {
          await _userRemote.setOnboardingComplete(uid);
        }
      });

  @override
  ResultFuture<void> setActiveCircle(String circleId) => guardResult(() async {
        final uid = _authRemote.currentFirebaseUser?.uid;
        if (uid == null) throw const AuthException('Not signed in');
        await _userRemote.setActiveCircle(uid, circleId);
        final profile = await _userRemote.getUser(uid);
        if (profile != null) {
          _cachedUser = profile;
          _controller.add(profile);
        }
      });

  @override
  ResultFuture<void> backfillCircleIds() => guardResult(() async {
        final uid = _authRemote.currentFirebaseUser?.uid;
        if (uid == null) return;
        await _userRemote.backfillCircleIds(uid);
      });

  Future<UserProfile> _ensureProfile(dynamic user) async {
    final uid = user.uid as String;
    final existing = await _userRemote.getUser(uid);
    if (existing != null) return existing;
    return _userRemote.upsertUser(
      UserProfile(
        id: uid,
        name: user.displayName ?? user.email?.split('@').first ?? 'Member',
        email: user.email ?? '',
        role: UserRole.family,
      ),
    );
  }

  bool get localOnboardingComplete => _preferences.getBool(_onboardingKey) ?? false;

  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    _controller.close();
  }
}
