import 'dart:convert';

import 'package:deenverse/controller/package_prayer_time_controller.dart';
import 'package:deenverse/util/app_data.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../data/model/restourent.dart';
import '../util/app_constants.dart';

class RestaurantController extends GetxController {
  RxList<Restaurant> restaurants = <Restaurant>[].obs;
  RxBool isLoading = false.obs;

  /* Future<void> fetchRestaurants() async {
    isLoading.value = true;
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      final url =
          // "https://zabi.alphawizzserver.com/api/listRestaurant?latitude=22.72147900&longitude=75.82842880";
          "https://zabi.alphawizzserver.com/api/listRestaurant?latitude=${position.latitude}&longitude=${position.longitude}";
      final response = await http.get(Uri.parse(url));
      print(response.body);
      print("sdfssdfs");
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['status'] == true) {
          final List data = body['data'];
          restaurants.value = data.map((e) => Restaurant.fromJson(e)).toList();
        }
      }
    } catch (e) {
      print("Error fetching restaurants: $e");
    }
    isLoading.value = false;
  }*/

  PrayerTimeController prayerController = Get.find<PrayerTimeController>();

  Future<void> fetchRestaurants() async {
    isLoading.value = true;
    try {
      /*Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      String city = placemarks.first.locality ?? 'Unknown';
      print("Current city: $city");*/

      final url =
          "${AppConstants.BASE_URL}/api/listRestaurant?latitude=$globalLatitude&longitude=$globalLongitude&radius=";
      print("near by restaurant $url");
      final response = await http.get(Uri.parse(url));

      print(response.body);
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['status'] == true) {
          final List data = body['data'];
          restaurants.value = data.map((e) => Restaurant.fromJson(e)).toList();
        }
      }
    } catch (e) {
      print("Error fetching restaurants: $e");
    }
    isLoading.value = false;
  }
}
