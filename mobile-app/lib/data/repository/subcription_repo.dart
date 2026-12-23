import 'dart:convert';

import 'package:deenverse/util/app_constants.dart';
import 'package:http/http.dart' as http;

import '../../util/shard_prefrences.dart';
import '../model/response/SubscriptionFeatureModel.dart';
import '../model/subcription_history_model.dart';

class SubscriptionRepo {
  final String baseUrl = "${AppConstants.BASE_URL}/api";

  Future<SubscriptionModel?> getUserSubscription() async {
    String token = await SharedPre.getStringValue(SharedPre.userToken);

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/userSubscription'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      print("get my plan history $baseUrl/userSubscription");
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return SubscriptionModel.fromJson(jsonData);
      } else {
        print('Failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error fetching subscription: $e');
      return null;
    }
  }

  Future<SubscriptionFeatureModel?> getSubscriptionFeature() async {
    String token = await SharedPre.getStringValue(SharedPre.userToken);

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/isSubscribed'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return SubscriptionFeatureModel.fromJson(jsonData);
      } else {
        print('Failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error fetching subscription: $e');
      return null;
    }
  }
}
