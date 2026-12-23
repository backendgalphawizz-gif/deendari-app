// repository/leaderboard_repo.dart

import 'dart:convert';
import 'package:deenverse/util/app_constants.dart';
import 'package:http/http.dart' as http;
import '../../util/shard_prefrences.dart';
import '../model/lederboard_model.dart';

import '../model/personal_rank_model.dart'; // adjust if needed

class LeaderboardRepo {
  Future<List<LeaderboardUser>> fetchLeaderboard() async {
    final url = Uri.parse('${AppConstants.BASE_URL}/api/leaderboard');
    String token = await SharedPre.getStringValue(SharedPre.userToken);

    final response = await http.get(url, headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });
print(response.body);
    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      if (body['status'] == true && body['data'] is List) {
        return (body['data'] as List)
            .map((e) => LeaderboardUser.fromJson(e))
            .toList();
      }
    }
    throw Exception('Failed to load leaderboard');
  }

  Future<PersonalRank> fetchPersonalRank() async {
    final url = Uri.parse('${AppConstants.BASE_URL}/api/personalRank');
    String token = await SharedPre.getStringValue(SharedPre.userToken);

    final response = await http.get(url, headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });
print("dgertyyyyyyyyyyyyyyyyyy${response.body}");
    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      if (body['status'] == true && body['data'] != null) {
        return PersonalRank.fromJson(body['data']);
      }
    }
    throw Exception('Failed to load personal rank');
  }
}
