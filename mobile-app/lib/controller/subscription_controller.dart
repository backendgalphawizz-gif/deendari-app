import 'package:get/get.dart';

import '../data/model/subcription_history_model.dart';
import '../data/repository/subcription_repo.dart';

class SubscriptionController extends GetxController {
  final SubscriptionRepo subscriptionRepo;

  SubscriptionController({required this.subscriptionRepo});

  var isLoading = false.obs;
  bool isAudioQuranVisible = false;
  bool CompassVisible = false;
  bool Nearby = false;
  bool Quran = false;
  bool qibla = false;
  bool dikir = false;
  bool kids = false;
  bool name = false;
  bool leaderboard = false;
  bool familymember = false;
  bool hadith = false;
  bool dua = false;
  bool zakatCalculator = false;
  bool customLibrary = false;
  bool setting = false;
  var subscriptionData = Rxn<Data>();
  var isSubscribed = false.obs;
  Future<void> fetchSubscription() async {
    isLoading.value = true;

    final response = await subscriptionRepo.getUserSubscription();

    if (response != null && response.status == true) {
      isSubscribed.value = true;
      subscriptionData.value = response.data;
      isAudioQuranVisible = subscriptionData.value?.plan?.audioQuran == 1;
      CompassVisible = subscriptionData.value?.plan?.qiblaDirection == 1;
      Nearby = subscriptionData.value?.plan?.nearbyMasjid == 1;
      Quran = subscriptionData.value?.plan?.quran == 1;
      qibla = subscriptionData.value?.plan?.qiblaDirection == 1;
      dikir = subscriptionData.value?.plan?.dikir == 1;
      kids = subscriptionData.value?.plan?.kids == 1;
      familymember = subscriptionData.value?.plan?.familyMember == 1;
      hadith = subscriptionData.value?.plan?.hadith == 1;
      zakatCalculator = subscriptionData.value?.plan?.zakatCalculator == 1;
      setting = subscriptionData.value?.plan?.prayerTiming == 1;
      leaderboard = subscriptionData.value?.plan?.leaderboard == 1;
      customLibrary = subscriptionData.value?.plan?.customLibrary == 1;
      name = subscriptionData.value?.plan?.name == 1;
    } else {
      isSubscribed.value = false;
      // Get.snackbar('Error', 'Failed to fetch subscription');
    }

    isLoading.value = false;
  }

  int? course;
  int? audioQuran;
  int? hadithh;
  int? islamicCalender;
  int? duas;
  int? dhikrs;
  int? nearbyMasjid;
  int? customLiabrary;
  int? nearbyRestaurant;

  Future<void> subscribeFeature() async {
    final response = await subscriptionRepo.getSubscriptionFeature();
    if (response?.status == true && response?.data != null) {
      final data = response!.data!;
      course = data.course;
      audioQuran = data.audioQuran;
      hadithh = data.hadith;
      islamicCalender = data.islamicCalendar;
      duas = data.dua;
      dhikrs = data.dhikr;
      nearbyMasjid = data.nearbyMasjid;
      customLiabrary = data.customLibrary;
      nearbyRestaurant = data.nearbyRestaurant;
    }
  }
}
