import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:deenverse/util/dimensions.dart';

// Global dedupe map for snackbars (message -> last shown time)
final Map<String, DateTime> _snackLastShown = {};
final Duration _snackCooldown = const Duration(seconds: 5);

void showCustomSnackBar(String message, {bool isError = true}) {
  try {
    // Filter out noisy server messages
    final msgLower = message.toLowerCase();
    if (msgLower.contains('data not found') || msgLower.contains('no data')) {
      // intentionally ignore these messages to avoid UI noise
      debugPrint('suppressing snackbar for message: $message');
      return;
    }

    // Deduplicate identical messages within cooldown
    final last = _snackLastShown[message];
    if (last != null && DateTime.now().difference(last) < _snackCooldown) {
      debugPrint('suppressing duplicate snackbar for message: $message');
      return;
    }
    _snackLastShown[message] = DateTime.now();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        Get.showSnackbar(GetSnackBar(
          backgroundColor: isError ? Colors.red : Colors.green,
          message: message,
          duration: const Duration(seconds: 3),
          snackStyle: SnackStyle.FLOATING,
          margin: const EdgeInsets.all(Dimensions.PADDING_SIZE_SMALL),
          borderRadius: 10,
          isDismissible: true,
          dismissDirection: DismissDirection.horizontal,
          snackPosition: SnackPosition.TOP,
        ));
      } catch (e) {
        // Swallow any errors that occur while showing snackbar (e.g. disposed overlay)
        debugPrint('showCustomSnackBar error: $e');
      }
    });
  } catch (e) {
    debugPrint('showCustomSnackBar scheduling error: $e');
  }
}

void showCustomSnackBarWithTitle(String title, String message,
    {bool isError = true}) {
  try {
    final msgLower = message.toLowerCase();
    if (msgLower.contains('data not found') || msgLower.contains('no data')) {
      debugPrint('suppressing snackbar for message: $message');
      return;
    }

    final combined = '$title|$message';
    final last = _snackLastShown[combined];
    if (last != null && DateTime.now().difference(last) < _snackCooldown) {
      debugPrint('suppressing duplicate snackbar for: $combined');
      return;
    }
    _snackLastShown[combined] = DateTime.now();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        Get.showSnackbar(GetSnackBar(
          title: title,
          message: message,
          backgroundColor: isError ? Colors.red : Colors.green,
          duration: const Duration(seconds: 3),
          snackStyle: SnackStyle.FLOATING,
          margin: const EdgeInsets.all(Dimensions.PADDING_SIZE_SMALL),
          borderRadius: 10,
          isDismissible: true,
          dismissDirection: DismissDirection.horizontal,
          snackPosition: SnackPosition.TOP,
        ));
      } catch (e) {
        debugPrint('showCustomSnackBarWithTitle error: $e');
      }
    });
  } catch (e) {
    debugPrint('showCustomSnackBarWithTitle scheduling error: $e');
  }
}
