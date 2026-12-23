import 'dart:convert';
import 'package:deenverse/util/shard_prefrences.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

/// Central service to handle 401/Unauthorized → auto logout & redirect to login.
class AuthService {
  /// Prevent multiple simultaneous logout calls.
  static bool _isLoggingOut = false;

  /// Call this from anywhere when a 401 / 403 / Unauthorized is received.
  static Future<void> handleUnauthorized() async {
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    try {
      debugPrint(
          '[AuthService] 401 detected – clearing session & redirecting to login');

      // 1. Clear all stored data (token, user info, etc.)
      await SharedPre.clearAll();

      // 2. Small delay so any in-flight UI settles
      await Future.delayed(const Duration(milliseconds: 300));

      // 3. Navigate to mobile-number/login screen & clear the whole stack
      Get.offAllNamed('/Enter_mobile_number_screen');
    } catch (e) {
      debugPrint('[AuthService] Error during auto-logout: $e');
    } finally {
      _isLoggingOut = false;
    }
  }

  /// Returns true if response is 401/403 AND triggers auto-logout.
  /// Usage:  if (AuthService.checkHttpResponse(response)) return;
  static bool checkHttpResponse(http.Response response) {
    if (response.statusCode == 401 || response.statusCode == 403) {
      handleUnauthorized();
      return true;
    }
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body['message']?.toString() == 'Unauthenticated.') {
        handleUnauthorized();
        return true;
      }
    } catch (_) {}
    return false;
  }
}
