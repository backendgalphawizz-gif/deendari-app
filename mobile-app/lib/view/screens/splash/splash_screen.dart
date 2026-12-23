import 'dart:async';

import 'package:deenverse/controller/package_prayer_time_controller.dart';
import 'package:deenverse/controller/splash_controller.dart';
import 'package:deenverse/util/images.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _splashDuration = Duration(milliseconds: 2000);

  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    Get.find<PrayerTimeController>().getCurrentLocation();
    _navigationTimer = Timer(_splashDuration, () {
      if (mounted) Get.find<SplashController>().navigator();
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              "assets/icon/splash.png",
              fit: BoxFit.cover,
            ),
          ),
          Center(
            child: Image.asset(
              Images.Splash_Logo,
              width: MediaQuery.of(context).size.width * 0.78,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
