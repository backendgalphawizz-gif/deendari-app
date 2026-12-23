// controller/coin_controller.dart

import 'package:get/get.dart';
import '../data/model/coin_history_model.dart';
import '../data/repository/coin_history_repo.dart';

class CoinController extends GetxController {
  final CoinRepo repo;

  CoinController({required this.repo});

  var coinHistoryList = <CoinHistory>[].obs;
  var isLoading = false.obs;
  var selectedTab = 'coin'.obs; // 'coin' or 'referral'

  void fetchHistory() async {
    try {
      isLoading.value = true;
      coinHistoryList.value = await repo.fetchCoinHistory();
    } catch (e) {
      print('Coin history error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void toggleTab(String tab) {
    selectedTab.value = tab;
  }
}
