import 'dart:math';

import 'package:flutter/foundation.dart';

/// Boundary for privileged operations that belong in Firebase Cloud Functions.
abstract interface class CloudFunctionClient {
  Future<String> mintInviteCode({
    required String circleId,
    required String createdBy,
  });

  Future<void> fanOutSos({required String circleId, required String sosId});

  Future<void> sendPushToUsers({
    required List<String> userIds,
    required String title,
    required String body,
    Map<String, String>? data,
  });
}

/// Development implementation used until callable Cloud Functions are deployed.
///
/// TODO: Replace this with a Firebase Functions client. Invite-code generation,
/// SOS fan-out, and push delivery must execute on a trusted backend in production.
class StubCloudFunctionClient implements CloudFunctionClient {
  StubCloudFunctionClient({Random? random}) : _random = random ?? Random();

  static const _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final Random _random;

  @override
  Future<String> mintInviteCode({
    required String circleId,
    required String createdBy,
  }) async {
    final code = List.generate(
      6,
      (_) => _alphabet[_random.nextInt(_alphabet.length)],
    ).join();
    debugPrint(
      'TODO Cloud Function mintInviteCode($circleId, $createdBy) -> $code',
    );
    return code;
  }

  @override
  Future<void> fanOutSos({
    required String circleId,
    required String sosId,
  }) async {
    debugPrint('TODO Cloud Function fanOutSos($circleId, $sosId)');
  }

  @override
  Future<void> sendPushToUsers({
    required List<String> userIds,
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    debugPrint(
      'TODO Cloud Function sendPushToUsers(${userIds.length} users, "$title")',
    );
  }
}
