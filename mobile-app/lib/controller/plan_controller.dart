import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../util/shard_prefrences.dart';
import '../data/model/response/olan_detail.dart';
import '../util/app_constants.dart';

class PlanController extends GetxController {
  RxBool isLoading = false.obs;
  RxList<PlanModel> plans = <PlanModel>[].obs;

  Future<void> fetchPlans() async {
    isLoading.value = true;
    String token = await SharedPre.getStringValue(SharedPre.userToken);

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.BASE_URL}/api/plan-list'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );
      print(response.body);
      print("vvvvvvvvvvvvvv");
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List data = decoded['data'];
        plans.value = data.map((e) => PlanModel.fromJson(e)).toList();
      } else {
        debugPrint('Error fetching plans: ${response.body}');
      }
    } catch (e) {
      debugPrint('Exception: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
