import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../util/app_constants.dart';
import '../util/shard_prefrences.dart';

class ReferralController extends GetxController {
  RxString referralCode = ''.obs;
  RxBool isLoading = false.obs;

  Future<void> fetchReferralCode() async {
    isLoading.value = true;

    try {
      final token = await SharedPre.getStringValue(SharedPre.userToken);
      log("tokennn $token");
      final response = await http.get(
        Uri.parse('${AppConstants.BASE_URL}/api/coupanCodesList'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print("sadadas $data");
        referralCode.value = data["data"]['referral_coupon'] ?? 'No Code';

        // if (data["status"] == true &&
        //     data["data"] != null &&
        //     data["data"] is List &&
        //     data["data"].isNotEmpty) {
        //
        // } else {
        //   referralCode.value = 'No Code';
        // }
      } else {
        referralCode.value = '';
      }
    } catch (e) {
      referralCode.value = '';
      print('API Error: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
