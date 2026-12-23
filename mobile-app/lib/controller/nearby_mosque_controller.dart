// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:deenverse/controller/quran_settings_controller.dart';
import 'package:deenverse/util/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geocoding/geocoding.dart';
import 'package:deenverse/controller/mosque_controller.dart';
import 'package:deenverse/view/base/custom_snackbar.dart';

class NearbyMosqueController extends GetxController {
  GlobalKey<FormState> nearbyMosqueFormKey = GlobalKey<FormState>();

// Get Address Variable =====>
  var location = '';
  double? latitude;
  double? longitude;
  RxString currentAddress = '--'.obs;
  late StreamSubscription<Position> streamSubscription;
  late LocationSettings locationSettings;
  RxBool isLocationDenied = false.obs;

  // New property to store the Position object
  Position? position;

// local variable
  var userLocation = ''.obs;
  var places = [].obs;
  RxBool isLoading = false.obs;
  List<String> splitKm = [];
  int kmToRadious = 2;

  var km = '2  KM'.obs;

  @override
  void onInit() {
    super.onInit();
    loadKmDropdownValue(km.value);
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    // 1. Try last known position for immediate results
    bool fetchedWithLastKnown = await _useLastKnownPosition();

    // 2. Request fresh location.
    // If we already fetched with last known, getLocation will check if
    // the new position is significantly different before fetching again.
    await getLocation(forceFetch: !fetchedWithLastKnown);
  }

  Future<bool> _useLastKnownPosition() async {
    try {
      Position? last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        position = last;
        userLocation.value = '${last.latitude},${last.longitude}';
        // Try to reverse geocode quickly
        try {
          List<Placemark> placemarks =
              await placemarkFromCoordinates(last.latitude, last.longitude);
          if (placemarks.isNotEmpty) {
            final p = placemarks.first;
            String formatted = '';
            if (p.subLocality != null && p.subLocality!.isNotEmpty)
              formatted += p.subLocality!;
            if (p.locality != null && p.locality!.isNotEmpty) {
              if (formatted.isNotEmpty) formatted += ', ';
              formatted += p.locality!;
            }
            if (formatted.isEmpty) {
              if (p.administrativeArea != null &&
                  p.administrativeArea!.isNotEmpty) {
                formatted = p.administrativeArea!;
              } else if (p.street != null && p.street!.isNotEmpty) {
                formatted = p.street!;
              }
            }
            if (formatted.isEmpty)
              formatted = '${last.latitude},${last.longitude}';
            currentAddress.value = formatted;
          }
        } catch (e) {
          if (kDebugMode) print('Last-known reverse geocode failed: $e');
        }

        // Trigger nearby google search and mosque API fetch quickly
        searchNearbyPlaces();
        try {
          if (Get.isRegistered<MosqueController>()) {
            final mosqueCtrl = Get.find<MosqueController>();
            await mosqueCtrl.fetchMosques(
                lat: last.latitude, lng: last.longitude);
            return true;
          }
        } catch (e) {
          if (kDebugMode)
            print('Failed to refresh MosqueController from last-known: $e');
        }
      }
    } catch (e) {
      if (kDebugMode) print('Error using last known position: $e');
    }
    return false;
  }

  Future<void> getLocation({bool forceFetch = false}) async {
    bool serviceEnabled = false;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // If not enabled, prompt user to enable location services
      await Geolocator.openLocationSettings();
      return;
    }

    // Check location permission status
    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      // If permission is denied, request permission from the user
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // If permission is still denied, notify user via safe snackbar
        showCustomSnackBarWithTitle(
          'location_permission_denied'.tr,
          "for_getting_Automatic_Prayer_Time_Nearby_Mosque_Qibla_Compass_need_to_enable_location_permission"
              .tr,
        );

        await prefs.setBool("isLocationDenied", true);
        bool? storedFontSize = prefs.getBool("isLocationDenied");
        if (storedFontSize != null) {
          isLocationDenied.value = storedFontSize;
        }

        return;
      }
    } else if (permission == LocationPermission.deniedForever) {
      // If permission is permanently denied, notify user and offer to open app settings
      showCustomSnackBarWithTitle(
        'location_Permission_Denied_Forever'.tr,
        "for_getting_Automatic_Prayer_Time_Nearby_Mosque_Qibla_Compass_need_to_enable_location_permission"
            .tr,
      );

      // Show a dialog with an action to open app settings (since our snackbar helper doesn't support mainButton)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          Get.dialog(AlertDialog(
            title: Text('location_Permission_Denied_Forever'.tr),
            content: Text(
                "for_getting_Automatic_Prayer_Time_Nearby_Mosque_Qibla_Compass_need_to_enable_location_permission"
                    .tr),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: Text('Cancel'.tr),
              ),
              ElevatedButton(
                onPressed: () {
                  openAppSettings();
                },
                child: Text('Open Settings'.tr),
              ),
            ],
          ));
        } catch (e) {
          if (kDebugMode) print('Failed to show settings dialog: $e');
        }
      });
      await prefs.setBool("isLocationDenied", true);
      bool? storedFontSize = prefs.getBool("isLocationDenied");
      if (storedFontSize != null) {
        isLocationDenied.value = storedFontSize;
      }
      return;
    }

    // If permission is granted, retrieve the current position

    if (serviceEnabled) {
      try {
        Position freshPosition = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);

        // Check if position is actually different from what we used in _useLastKnownPosition
        bool isDifferent = true;
        if (position != null && !forceFetch) {
          double distance = Geolocator.distanceBetween(
              position!.latitude,
              position!.longitude,
              freshPosition.latitude,
              freshPosition.longitude);
          // If distance moved is less than 50 meters, don't bother fetching mosque list again
          if (distance < 50) {
            isDifferent = false;
          }
        }

        this.position = freshPosition;
        // Keep coordinates for API usage
        userLocation.value =
            '${freshPosition.latitude},${freshPosition.longitude}';

        // Try reverse geocoding to get a human-readable address and store in currentAddress
        try {
          List<Placemark> placemarks = await placemarkFromCoordinates(
              freshPosition.latitude, freshPosition.longitude);
          if (placemarks.isNotEmpty) {
            final p = placemarks.first;
            // Prefer subLocality or locality for neighborhood-like display
            String formatted = '';
            if (p.subLocality != null && p.subLocality!.isNotEmpty) {
              formatted += p.subLocality!;
            }
            if (p.locality != null && p.locality!.isNotEmpty) {
              if (formatted.isNotEmpty) formatted += ', ';
              formatted += p.locality!;
            }
            if (formatted.isEmpty) {
              // Fallback to administrative area or thoroughfare
              if (p.administrativeArea != null &&
                  p.administrativeArea!.isNotEmpty) {
                formatted = p.administrativeArea!;
              } else if (p.street != null && p.street!.isNotEmpty) {
                formatted = p.street!;
              }
            }
            // If still empty, fallback to coordinates
            if (formatted.isEmpty)
              formatted =
                  '${freshPosition.latitude},${freshPosition.longitude}';

            currentAddress.value = formatted;
          } else {
            currentAddress.value =
                '${freshPosition.latitude},${freshPosition.longitude}';
          }
        } catch (e) {
          // If reverse geocoding fails, keep coordinates as fallback
          currentAddress.value =
              '${freshPosition.latitude},${freshPosition.longitude}';
          if (kDebugMode) print('Reverse geocoding failed: $e');
        }

        if (isDifferent || forceFetch) {
          // Update nearby places (Google Places) based on the new coordinates
          searchNearbyPlaces();
          // Also refresh the app's mosque list (listMosque API) so Nearby Trust list (MosqueController) updates
          try {
            if (Get.isRegistered<MosqueController>()) {
              final mosqueCtrl = Get.find<MosqueController>();
              await mosqueCtrl.fetchMosques(
                  lat: freshPosition.latitude, lng: freshPosition.longitude);
            }
          } catch (e) {
            if (kDebugMode) print('Failed to refresh MosqueController: $e');
          }
        }
        update();
      } catch (e) {
        await prefs.setBool("isLocationDenied", true);
        bool? storedFontSize = prefs.getBool("isLocationDenied");
        if (storedFontSize != null) {
          isLocationDenied.value = storedFontSize;
        }

        showCustomSnackBarWithTitle(
          'location_Permission_Denied_Forever'.tr,
          "for_getting_Automatic_Prayer_Time_Nearby_Mosque_Qibla_Compass_need_to_enable_location_permission"
              .tr,
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          try {
            Get.dialog(AlertDialog(
              title: Text('location_Permission_Denied_Forever'.tr),
              content: Text(
                  "for_getting_Automatic_Prayer_Time_Nearby_Mosque_Qibla_Compass_need_to_enable_location_permission"
                      .tr),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: Text('Cancel'.tr),
                ),
                ElevatedButton(
                  onPressed: () {
                    openAppSettings();
                  },
                  child: Text('Open Settings'.tr),
                ),
              ],
            ));
          } catch (e) {
            if (kDebugMode) print('Failed to show settings dialog: $e');
          }
        });
      }
    }
  }

  void searchNearbyPlaces() async {
    // print("Call searchNearbyPlaces function");
    // print(AppConstants.MAPS_API_KEY);

    final settings = Get.find<SettingsController>().mosqueSettingsApiData;
    final String apiKey =
        settings?.data?.googleMapKey ?? AppConstants.MAPS_API_KEY;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool("isLocationDenied", false);
    bool? storedFontSize = prefs.getBool("isLocationDenied");
    if (storedFontSize != null) {
      isLocationDenied.value = storedFontSize;
    }
    try {
      isLoading(true);
      // Use apiKey configured in settings; fallback to empty string if not available
      final key = apiKey.replaceAll('"', '');
      var url =
          '${AppConstants.NEARBY_MOSQUE_URL}/json?location=${userLocation.value}&radius=${3000 * kmToRadious}&type=mosque&key=$key';
      var response = await http.get(Uri.parse(url));
      var decoded = json.decode(response.body);
      places.value = decoded['results'];
    } catch (e) {
      // rethrow;
      if (kDebugMode) {
        print("Near By Mosque api Error: $e");
      }
    } finally {
      isLoading(false);
    }
  }

// search by distance function
  void loadKmDropdownValue(String newValue) async {
    km.value = newValue;
    splitKm = km.split(" ");
    kmToRadious = int.parse(splitKm[0]);
    update();
  }
}
