import 'dart:convert';

import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:http/http.dart' as http;
import '../data/model/refferal_model.dart';
import '../util/app_constants.dart';
import '../util/shard_prefrences.dart';

class CoinHistoryController extends GetxController {
  var isLoading = false.obs;
  var historyList = <CoinHistoryModel>[].obs;

  Future<void> fetchCoinHistory() async {
    isLoading.value = true;

    try {
      String token = await SharedPre.getStringValue(SharedPre.userToken);
      final response = await http.get(
        Uri.parse("${AppConstants.BASE_URL}/api/referralHistoryList"),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print(response.body);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == true && data['data'] != null) {
          final List list = data['data'];
          historyList.value =
              list.map((item) => CoinHistoryModel.fromJson(item)).toList();
        }
      } else {
        print("Error: ${response.statusCode}");
      }
    } catch (e) {
      print("Exception: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
