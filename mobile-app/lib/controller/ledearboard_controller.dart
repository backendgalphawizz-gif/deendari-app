// controller/leaderboard_controller.dart

import 'package:get/get.dart';

import '../data/model/lederboard_model.dart';
import '../data/model/personal_rank_model.dart';
import '../data/repository/ledearboard_repo.dart';

class LeaderboardController extends GetxController {
  final LeaderboardRepo repo;

  LeaderboardController({required this.repo});

  RxList<LeaderboardUser> users = <LeaderboardUser>[].obs;
  Rx<PersonalRank?> personalRank = Rx<PersonalRank?>(null);
  RxBool isLoading = false.obs;
  var totalPoints = 0.obs;
  @override
  void onInit() {
    super.onInit();
    fetchLeaderboard();
    fetchPersonalRank(); // ✅ Make sure this is called
  }

  void fetchLeaderboard() async {
    try {
      isLoading.value = true;
      final result = await repo.fetchLeaderboard();
      users.value = result;
    } catch (e) {
      print('Error loading leaderboard: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // void fetchPersonalRank() async {
  //   try {
  //     personalRank.value = await repo.fetchPersonalRank();
  //
  //   } catch (e) {
  //     print('Personal Rank Error: $e');
  //   }

  Future<void> fetchPersonalRank() async {
    try {
      final data = await repo.fetchPersonalRank();
      personalRank.value = data;
      totalPoints.value = data.referralPoints;
      print("Personal Rank Data: ${personalRank.value}");
    } catch (e) {
      print('Personal Rank Error: $e');
    }
  }
}
