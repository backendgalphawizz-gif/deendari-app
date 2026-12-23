import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class FcmHelper {
  static String? _cachedToken;
  static bool _refreshListenerSet = false;

  static Future<void> setupTokenRefreshListener() async {
    if (_refreshListenerSet) return;
    _refreshListenerSet = true;

    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      _cachedToken = token;
      debugPrint('FCM token refreshed: $token');
    });
  }

  static Future<void> requestNotificationPermissionIfNeeded() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;

    final status = await Permission.notification.status;
    if (!status.isGranted) {
      await Permission.notification.request();
    }
  }

  /// Fetches FCM token with retries. Returns null if the service is temporarily
  /// unavailable (e.g. Google Play Services still initializing).
  static Future<String?> getToken({int maxAttempts = 3}) async {
    if (_cachedToken != null) return _cachedToken;

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          _cachedToken = token;
          return token;
        }
      } catch (e) {
        debugPrint('FCM getToken attempt $attempt/$maxAttempts failed: $e');
        if (attempt < maxAttempts) {
          await Future.delayed(Duration(seconds: attempt * 2));
        }
      }
    }
    return null;
  }
}
