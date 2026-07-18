import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Saves the device FCM token on the signed-in user document.
class FcmTokenHelper {
  FcmTokenHelper({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;

  /// Syncs the FCM token. Never throws — APNS may not be ready yet on iOS
  /// (simulator / cold start). Callers can retry via [onTokenRefresh].
  Future<void> syncToken(String userId) async {
    try {
      if (!kIsWeb && Platform.isIOS) {
        final apnsReady = await _waitForApnsToken();
        if (!apnsReady) {
          debugPrint('FCM: APNS token not ready yet — skipping getToken()');
          return;
        }
      }

      final token = await _messaging.getToken();
      if (token == null || token.isEmpty) return;

      await _firestore.doc(FirestorePaths.user(userId)).set(
        {
          'fcmTokens': FieldValue.arrayUnion([token]),
          'fcmUpdatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } on FirebaseException catch (e) {
      // Common on iOS before APNS registration completes.
      if (e.code == 'apns-token-not-set') {
        debugPrint('FCM: APNS token not set — will retry on token refresh');
        return;
      }
      debugPrint('FCM syncToken failed: ${e.code} ${e.message}');
    } catch (e) {
      debugPrint('FCM syncToken failed: $e');
    }
  }

  /// Polls briefly for an APNS token. Returns false if still unavailable.
  Future<bool> _waitForApnsToken() async {
    for (var i = 0; i < 5; i++) {
      try {
        final apns = await _messaging.getAPNSToken();
        if (apns != null && apns.isNotEmpty) return true;
      } catch (_) {}
      await Future<void>.delayed(Duration(milliseconds: 300 * (i + 1)));
    }
    return false;
  }
}
