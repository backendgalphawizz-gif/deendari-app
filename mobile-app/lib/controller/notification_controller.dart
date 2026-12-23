import 'dart:convert';
import 'package:deenverse/data/model/notification_model.dart';
import 'package:deenverse/helper/auth_service.dart';
import 'package:deenverse/util/app_constants.dart';
import 'package:deenverse/util/shard_prefrences.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class NotificationController extends GetxController {
  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMsg = ''.obs;
  final RxInt unreadCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    try {
      isLoading.value = true;
      hasError.value = false;
      errorMsg.value = '';

      final token = await SharedPre.getStringValue(SharedPre.userToken);
      final uri = Uri.parse('${AppConstants.BASE_URL}/api/my-notifications');
      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (AuthService.checkHttpResponse(response)) return;

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['status'] == true) {
          final dataWrapper = body['data'];
          final List rawList = dataWrapper['data'] as List? ?? [];
          final list =
              rawList.map((e) => NotificationModel.fromJson(e)).toList();
          notifications.value = list;
          unreadCount.value = list.where((n) => !n.isRead).length;
        }
      } else {
        hasError.value = true;
        errorMsg.value = 'Failed to load notifications';
      }
    } catch (e) {
      hasError.value = true;
      errorMsg.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // ✅ Mark all as read — API call + local update
  Future<void> markAllAsRead() async {
    try {
      final token = await SharedPre.getStringValue(SharedPre.userToken);
      final uri =
          Uri.parse('${AppConstants.BASE_URL}/api/my-notifications/read-all');

      final response = await http.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        // ✅ Locally mark all as read so UI updates instantly
        notifications.value =
            notifications.map((n) => n.copyWith(isRead: true)).toList();
        // ✅ Badge count zero
        unreadCount.value = 0;
      } else {
        debugPrint('markAllAsRead failed: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('markAllAsRead error: $e');
    }
  }

  static String resolveImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';
    if (imagePath.startsWith('http')) return imagePath;
    final path = imagePath.replaceFirst(RegExp(r'^/+'), '');
    if (path.startsWith('assets/') || path.startsWith('storage/')) {
      return '${AppConstants.BASE_URL}/$path';
    }
    return '${AppConstants.BASE_URL}/public/storage/$path';
  }
}
