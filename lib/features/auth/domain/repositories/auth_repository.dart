import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/utils/result.dart';

abstract interface class AuthRepository {
  Stream<UserProfile?> watchAuthState();

  UserProfile? get currentUser;

  ResultFuture<UserProfile> signInWithEmail({
    required String email,
    required String password,
  });

  ResultFuture<UserProfile> registerWithEmail({
    required String name,
    required String email,
    required String password,
  });

  ResultFuture<UserProfile> signInWithGoogle();

  ResultFuture<UserProfile> signInWithApple();

  ResultFuture<void> sendPasswordResetEmail(String email);

  ResultFuture<void> verifyPhoneOtp({
    required String phoneNumber,
    required String otp,
  });

  ResultFuture<void> signOut();

  ResultFuture<void> deleteAccount();

  ResultFuture<UserProfile> createProfile({
    required String name,
    required UserRole role,
    String? phoneNumber,
    String? avatarUrl,
  });

  ResultFuture<void> completeOnboarding();

  ResultFuture<void> setActiveCircle(String circleId);

  ResultFuture<void> backfillCircleIds();
}
