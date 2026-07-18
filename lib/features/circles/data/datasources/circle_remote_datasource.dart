import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/exceptions.dart';
import 'package:familysafecircle/features/family/data/datasources/family_remote_datasource.dart';
import 'package:flutter/foundation.dart';

abstract interface class CircleRemoteDataSource {
  Stream<List<CircleEntity>> watchUserCircles(List<String> circleIds);
  Future<CircleEntity> createCircle({
    required String name,
    required String ownerId,
    required String memberName,
    required CircleType type,
    String? imageUrl,
    String? colorKey,
  });
  Future<void> leaveCircle({
    required String circleId,
    required String userId,
  });
  Future<void> ensureCircleType(String circleId);
}

class CircleRemoteDataSourceImpl implements CircleRemoteDataSource {
  CircleRemoteDataSourceImpl({
    required FamilyRemoteDataSource familyRemote,
    FirebaseFirestore? firestore,
  })  : _family = familyRemote,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FamilyRemoteDataSource _family;
  final FirebaseFirestore _firestore;

  @override
  Stream<List<CircleEntity>> watchUserCircles(List<String> circleIds) {
    if (circleIds.isEmpty) {
      return Stream.value(const []);
    }

    late final StreamController<List<CircleEntity>> controller;
    final subs = <StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>>[];
    var loadInFlight = false;

    Future<void> load() async {
      if (loadInFlight || controller.isClosed) return;
      loadInFlight = true;
      try {
        final circles = <CircleEntity>[];
        for (final id in circleIds) {
          try {
            final c = await _family
                .getCircle(id)
                .timeout(const Duration(seconds: 8));
            if (c != null) circles.add(c);
          } catch (e) {
            debugPrint('watchUserCircles: getCircle($id) failed: $e');
          }
        }
        circles.sort((a, b) => a.name.compareTo(b.name));
        if (!controller.isClosed) controller.add(circles);
      } catch (e, st) {
        debugPrint('watchUserCircles load failed: $e');
        if (!controller.isClosed) controller.addError(e, st);
      } finally {
        loadInFlight = false;
      }
    }

    controller = StreamController<List<CircleEntity>>(
      onListen: () {
        // ignore: discarded_futures
        load();
        for (final id in circleIds) {
          subs.add(
            _firestore.doc(FirestorePaths.circle(id)).snapshots().listen(
              (_) {
                // ignore: discarded_futures
                load();
              },
              onError: (Object e, StackTrace st) {
                debugPrint('circle snapshot error ($id): $e');
                // Still try to surface whatever we can load.
                // ignore: discarded_futures
                load();
              },
            ),
          );
        }
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
      },
    );

    return controller.stream;
  }

  @override
  Future<CircleEntity> createCircle({
    required String name,
    required String ownerId,
    required String memberName,
    required CircleType type,
    String? imageUrl,
    String? colorKey,
  }) {
    return _family.createCircle(
      name: name,
      ownerId: ownerId,
      memberName: memberName,
      type: type,
      imageUrl: imageUrl,
      colorKey: colorKey,
    );
  }

  @override
  Future<void> leaveCircle({
    required String circleId,
    required String userId,
  }) async {
    try {
      await _firestore.doc(FirestorePaths.member(circleId, userId)).delete();
      await _firestore.doc(FirestorePaths.circle(circleId)).update({
        'memberIds': FieldValue.arrayRemove([userId]),
      });
      try {
        await _firestore
            .doc(FirestorePaths.circlePermission(userId, circleId))
            .delete();
      } catch (_) {}

      final userRef = _firestore.doc(FirestorePaths.user(userId));
      final userDoc = await userRef.get();
      final data = userDoc.data() ?? {};
      final active = data['activeCircleId'] as String?;
      final remaining = List<String>.from(data['circleIds'] ?? const [])
        ..remove(circleId);

      await userRef.set({
        'circleIds': FieldValue.arrayRemove([circleId]),
        if (active == circleId)
          'activeCircleId': remaining.isNotEmpty ? remaining.first : null,
      }, SetOptions(merge: true));
    } catch (e) {
      throw ServerException('Failed to leave circle: $e');
    }
  }

  @override
  Future<void> ensureCircleType(String circleId) async {
    try {
      final doc = await _firestore
          .doc(FirestorePaths.circle(circleId))
          .get()
          .timeout(const Duration(seconds: 8));
      if (!doc.exists) return;
      if (doc.data()?['type'] == null) {
        await _firestore.doc(FirestorePaths.circle(circleId)).set(
          {'type': CircleType.family.name, 'colorKey': 'teal'},
          SetOptions(merge: true),
        );
      }
    } catch (e) {
      debugPrint('ensureCircleType($circleId) failed: $e');
    }
  }
}
