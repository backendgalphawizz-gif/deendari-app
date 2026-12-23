import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_disposable.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import '../data/repository/splash_repo.dart';
import '../helper/route_helper.dart';
import '../util/shard_prefrences.dart';

class SplashController extends GetxController implements GetxService {
  final SplashRepo splashRepo;

  SplashController({required this.splashRepo});
  Future<void> navigator() async {
    bool isLoggedIn = await SharedPre.getBoolValue(SharedPre.isLogin) ?? false;
    String? userId = await SharedPre.getValue('userId');

    print("isLoggedIn: $isLoggedIn, userId: $userId");

    if (userId != null && userId.isNotEmpty) {
      Get.offAllNamed(RouteHelper.bottomNavbar);
    } else {
      Get.offAllNamed(RouteHelper.LanguageScreen); // replace with your actual route
    }
  }

 /* Future<void> navigator() async {
    await Future.delayed(const Duration(seconds: 2));

    // Check if user is logged in
    bool isLoggedIn = await SharedPre.getBoolValue(SharedPre.isLogin) ?? false;
print("gggggggggggggggggggg${isLoggedIn}");
    if (isLoggedIn) {
      Get.offAllNamed(RouteHelper.bottomNavbar);
    } else {
      Get.offAllNamed(RouteHelper.LanguageScreen); // replace with your login route
    }
  }*/
}
