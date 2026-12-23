// repository/coin_repo.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../util/app_constants.dart';
import '../../util/shard_prefrences.dart';
import '../model/coin_history_model.dart';

class CoinRepo {
  Future<List<CoinHistory>> fetchCoinHistory() async {
    final url = Uri.parse('${AppConstants.BASE_URL}/api/userPointsHistory');
    String token = await SharedPre.getStringValue(SharedPre.userToken);

    final response = await http.get(url, headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == true && data['data'] is List) {
        return (data['data'] as List).map((e) => CoinHistory.fromJson(e)).toList();
      }
    }
    throw Exception('Failed to load coin history');
  }
}
