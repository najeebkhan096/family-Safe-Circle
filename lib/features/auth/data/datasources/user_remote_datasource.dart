import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/exceptions.dart';

abstract interface class UserRemoteDataSource {
  Stream<UserProfile?> watchUser(String userId);
  Future<UserProfile?> getUser(String userId);
  Future<UserProfile> upsertUser(UserProfile profile);
  Future<void> setOnboardingComplete(String userId);
  Future<bool> isOnboardingComplete(String userId);
  Future<void> deleteUser(String userId);
  Future<void> setActiveCircle(String userId, String circleId);
  Future<void> backfillCircleIds(String userId);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  UserRemoteDataSourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Stream<UserProfile?> watchUser(String userId) {
    return _firestore.doc(FirestorePaths.user(userId)).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return _fromMap(doc.id, doc.data()!);
    });
  }

  @override
  Future<UserProfile?> getUser(String userId) async {
    final doc = await _firestore.doc(FirestorePaths.user(userId)).get();
    if (!doc.exists || doc.data() == null) return null;
    return _fromMap(doc.id, doc.data()!);
  }

  @override
  Future<UserProfile> upsertUser(UserProfile profile) async {
    try {
      await _firestore.doc(FirestorePaths.user(profile.id)).set(
        _toMap(profile),
        SetOptions(merge: true),
      );
      return profile;
    } catch (e) {
      throw ServerException('Failed to save profile: $e');
    }
  }

  @override
  Future<void> setOnboardingComplete(String userId) async {
    await _firestore.doc(FirestorePaths.user(userId)).set(
      {'onboardingComplete': true},
      SetOptions(merge: true),
    );
  }

  @override
  Future<bool> isOnboardingComplete(String userId) async {
    final doc = await _firestore.doc(FirestorePaths.user(userId)).get();
    return doc.data()?['onboardingComplete'] == true;
  }

  @override
  Future<void> deleteUser(String userId) async {
    await _firestore.doc(FirestorePaths.user(userId)).delete();
  }

  @override
  Future<void> setActiveCircle(String userId, String circleId) async {
    await _firestore.doc(FirestorePaths.user(userId)).set(
      {
        'activeCircleId': circleId,
        'circleIds': FieldValue.arrayUnion([circleId]),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> backfillCircleIds(String userId) async {
    final doc = await _firestore.doc(FirestorePaths.user(userId)).get();
    if (!doc.exists || doc.data() == null) return;
    final data = doc.data()!;
    final active = data['activeCircleId'] as String?;
    final ids = List<String>.from(data['circleIds'] ?? const []);
    if (ids.isNotEmpty || active == null || active.isEmpty) return;
    await _firestore.doc(FirestorePaths.user(userId)).set(
      {'circleIds': [active]},
      SetOptions(merge: true),
    );
    final circleDoc = await _firestore.doc(FirestorePaths.circle(active)).get();
    if (circleDoc.exists && circleDoc.data()?['type'] == null) {
      await _firestore.doc(FirestorePaths.circle(active)).set(
        {'type': CircleType.family.name, 'colorKey': 'teal'},
        SetOptions(merge: true),
      );
    }
  }

  UserProfile _fromMap(String id, Map<String, dynamic> data) {
    final active = data['activeCircleId'] as String?;
    final ids = List<String>.from(data['circleIds'] ?? const []);
    return UserProfile(
      id: id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: _roleFromString(data['role'] as String?),
      avatarUrl: data['avatarUrl'] as String?,
      phoneNumber: data['phoneNumber'] as String?,
      activeCircleId: active,
      circleIds: ids.isNotEmpty
          ? ids
          : (active != null && active.isNotEmpty ? [active] : const []),
      subscriptionTier: data['subscriptionTier'] == 'premium'
          ? SubscriptionTier.premium
          : SubscriptionTier.free,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> _toMap(UserProfile profile) => {
        'name': profile.name,
        'email': profile.email,
        'role': profile.role.name,
        if (profile.avatarUrl != null) 'avatarUrl': profile.avatarUrl,
        if (profile.phoneNumber != null) 'phoneNumber': profile.phoneNumber,
        if (profile.activeCircleId != null)
          'activeCircleId': profile.activeCircleId,
        if (profile.circleIds.isNotEmpty) 'circleIds': profile.circleIds,
        'subscriptionTier': profile.subscriptionTier.name,
        'updatedAt': FieldValue.serverTimestamp(),
        if (profile.createdAt == null) 'createdAt': FieldValue.serverTimestamp(),
      };

  UserRole _roleFromString(String? value) => switch (value) {
        'parent' => UserRole.parent,
        'child' => UserRole.child,
        'guardian' => UserRole.guardian,
        _ => UserRole.family,
      };
}
