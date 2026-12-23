import 'dart:async';
import 'dart:io';

import 'package:deenverse/util/app_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/api/api_client.dart';
import '../data/model/response/city_model.dart';
import '../data/model/response/todays_prayer_time_model.dart';
import '../helper/date_converter.dart';
import '../util/app_constants.dart';
import '../util/shard_prefrences.dart';

class PrayerTimeController extends GetxController implements GetxService {
  final ApiClient apiClient;
  PrayerTimeController({required this.apiClient});

  RxBool isprayerTimeLoading = false.obs;
  PrayerTimeModel? prayerTimeModel;

// Prayer Time
  TextEditingController citySearchController = TextEditingController();
  final RxString search = ''.obs;

  RxString fajrStart = "--".obs;
  RxString sunriseStart = "--".obs;
  RxString dhuhrStart = "--".obs;
  RxString asrStart = "--".obs;
  RxString magribStart = "--".obs;
  RxString ishaStart = "--".obs;
  RxString currentWaktTime = "--".obs;
  RxString currentWaqtName = "--".obs;

  RxString currentAddress = '--'.obs;
  RxString saveAddress = '--'.obs;
  RxBool isLocationDenied = false.obs;

  RxBool isPrayerTimes = false.obs;
  double? latitude;
  double? longitude;
  String? saveLocalStoreCity;
  bool _locationFetched =
      false; // guard: prevent multiple getCurrentLocation calls

  @override
  void onInit() {
    if (!_locationFetched) {
      _locationFetched = true;
      getCurrentLocation();
    }
  }

  // Calculation Methods
  final List<Map<String, String>> _calculationMethod = [
    {'id': '0', 'value': 'JAFARI'},
    {'id': '1', 'value': 'KARACHI'},
    {'id': '2', 'value': 'ISNA'},
    {'id': '3', 'value': 'MWL'},
    {'id': '4', 'value': 'MAKKAH'},
    {'id': '5', 'value': 'EGYPT'},
    {'id': '7', 'value': 'TEHRAN'},
    {'id': '8', 'value': 'GULF'},
    {'id': '9', 'value': 'KUWAIT'},
    {'id': '10', 'value': 'QATAR'},
    {'id': '11', 'value': 'SINGAPORE'},
    {'id': '12', 'value': 'FRANCE'},
    {'id': '13', 'value': 'TURKEY'},
    {'id': '14', 'value': 'RUSSIA'},
    {'id': '15', 'value': 'MOONSIGHTING'},
    {'id': '16', 'value': 'DUBAI'},
    {'id': '17', 'value': 'JAKIM'},
    {'id': '18', 'value': 'TUNISIA'},
    {'id': '19', 'value': 'ALGERIA'},
    {'id': '20', 'value': 'KEMENAG'},
    {'id': '21', 'value': 'MOROCCO'},
    {'id': '22', 'value': 'PORTUGAL'},
    {'id': '23', 'value': 'JORDAN'},
  ];

  List<Map<String, String>> get calculationMethod => _calculationMethod;
  String? _selectedCalculationMethod;
  String? get selectedCalculationMethod => _selectedCalculationMethod;

  // Madhab List
  final List<Map<String, String>> _prayerMadhabList = [
    {'id': 'STANDARD', 'value': 'STANDARD'},
    {'id': 'HANAFI', 'value': 'HANAFI'},
  ];

  List<Map<String, String>> get prayerMadhabList => _prayerMadhabList;

  String? _selectedPrayerMadhab;
  String? get selectedPrayerMadhab => _selectedPrayerMadhab;

  /// Load the settings from local storage or set default values.
  Future<void> loadPrayerTimeSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Load Calculation Method
    String? savedMethod = prefs.getString('selectedCalculationMethod');
    if (savedMethod == null) {
      Map<String, String> defaultMethod = {'id': '1', 'value': 'KARACHI'};
      await prefs.setString('selectedCalculationMethod', defaultMethod['id']!);
      _selectedCalculationMethod = defaultMethod['id'];
    } else {
      _selectedCalculationMethod = savedMethod;
    }

    // Load Prayer Madhab
    String? savedMadhab = prefs.getString('selectedPrayerMadhab');
    if (savedMadhab == null) {
      Map<String, String> defaultMadhab = {
        'id': 'STANDARD',
        'value': 'STANDARD'
      };
      await prefs.setString('selectedPrayerMadhab', defaultMadhab['id']!);
      _selectedPrayerMadhab = defaultMadhab['id'];
    } else {
      _selectedPrayerMadhab = savedMadhab;
    }

    update();
  }

  /// Set a new calculation method and save it in local storage.
  Future<void> setSelectedCalculationMethod(String? value) async {
    if (value != null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('selectedCalculationMethod', value);
      _selectedCalculationMethod = value;
      update();
    }
  }

  /// Set a new prayer Madhab and save it in local storage.
  Future<void> setSelectedPrayerMadhab(String? value) async {
    if (value != null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('selectedPrayerMadhab', value);
      _selectedPrayerMadhab = value;
      update();
    }
  }

  getCurrentLocation() async {
    print("init print");
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    saveLocalStoreCity = prefs.getString(AppConstants.saveCityName);
    saveAddress.value = prefs.getString(AppConstants.saveCityName) ?? "";

    List<Placemark> addressList =
        await placemarkFromCoordinates(position.latitude, position.longitude);
    final callAddress = addressList.first;

    // ==========================================
    // FIX: Generate Full Address
    // ==========================================
    String fullAddress = [
      callAddress.street,
      callAddress.subLocality,
      callAddress.locality,
      callAddress.subAdministrativeArea,
      callAddress.administrativeArea,
      callAddress.postalCode,
      callAddress.country
    ]
        .where((element) =>
            element != null && element.toString().trim().isNotEmpty)
        .join(", ");

    currentAddress.value = fullAddress;

    if (kDebugMode) {
      print("Full Address: $fullAddress");
    }
    // ==========================================

    latitude = position.latitude;
    longitude = position.longitude;
    globalLatitude = latitude!;
    globalLongitude = longitude!;
    print("lelelelelel $latitude ferff $longitude");

    final isPrayerTme = prefs.getBool(AppConstants.isPrayerTme);
    bool isTimeTrue = prefs.getBool(AppConstants.isPrayerTme) ?? false;

    isPrayerTimes.value = isTimeTrue;
    debugPrint("isTimeTrue: ${isPrayerTimes.value}");

    final saveCityName = prefs.getString(AppConstants.saveCityName);

    // Token fix: update apiClient token before any API call
    String token = await SharedPre.getStringValue(SharedPre.userToken);
    if (token.isNotEmpty) {
      apiClient.updateHeader(token);
    }

    fetchPrayerTime(
        reload: false,
        isManualPrayerTme: isPrayerTme ?? false,
        manualCity: saveCityName ?? currentAddress.toString(),
        lat: globalLatitude,
        lng: globalLongitude);

    await updateLatLng(lat: globalLatitude, lng: globalLongitude);
  }

// get dua list form here
  Future<void> fetchPrayerTime({
    bool reload = true,
    bool isManualPrayerTme = false,
    String? manualCity,
    double? lat,
    double? lng,
  }) async {
    try {
      // ── Token fix: ensure apiClient has latest token before request ──
      String token = await SharedPre.getStringValue(SharedPre.userToken);
      if (token.isNotEmpty) {
        apiClient.updateHeader(token);
      }
      print('PrintDatasfsdsd____gdfgdfgdgdgdgdgdgdgdg_____');
      print('TOKEN FOR PRAYER API: $token');
      loadPrayerTimeSettings();
      reload ? isprayerTimeLoading(true) : isprayerTimeLoading(false);
      DateTime currentDate = DateTime.now();
      String formattedDate = DateFormat('yyyy-MM-dd').format(currentDate);
      var prayerMethod = _selectedCalculationMethod;
      var school = _selectedPrayerMadhab;
      var timezone = await FlutterTimezone.getLocalTimezone();

      final response =
          await apiClient.postData(AppConstants.TODAYS_PRAYER_TIME, {
        // "type": isManualPrayerTme ? "manual" : "automatic",
        "type": "automatic",
        "date": formattedDate,
        // "city": isManualPrayerTme ? manualCity ?? "" : currentAddress.value,
        // "city": currentAddress.value,
        "lat": globalLatitude,
        "lng": globalLongitude,
        "prayer_method": "$prayerMethod",
        // "school": "$school",
        "school": "HANAFI",
        "timezone": timezone,
        // 'user_id': userId.toString()
      });
      print('todaypeflfgefj_________${response.request}_____');
      print(
          "typessssssss:${isManualPrayerTme}date:$formattedDate city${isManualPrayerTme}lat${globalLatitude}lng${globalLongitude}prayer_method${prayerMethod}school${school}timezone$timezone");
      if (response.statusCode == 200) {
        prayerTimeModel = PrayerTimeModel.fromJson(response.body);
        // current wakt and time show

        prayerNameAndTimes();
        await updateLatLng(lat: globalLatitude, lng: globalLongitude);
        // await updateLatLng();
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching data: $e");
      }
    } finally {
      isprayerTimeLoading(false);
      update();
    }
  }

  updateLatLng({
    bool reload = true,
    double? lat,
    double? lng,
  }) async {
    print("asdkjhajshdjadhgagd");
    String token = await SharedPre.getStringValue(SharedPre.userToken);
    var headers = {
      'Authorization': 'Bearer $token',
      'Cookie':
          '1VOyKHZZaLAytqe3ty2qDITtQDpd1NqqLGEFy5Ws=eyJpdiI6InZZdms0dUhNK1ErOUJ5VHc5S2ljUHc9PSIsInZhbHVlIjoiUUpiNlhUSERaY0UrOGxyL3dSREFETmxDeVFQazFVRklTMmE5amZEQjgwcDVFbDhBSkVHVVV1RmdYNXhSSUhSRm9qYmNNdmp0RUhwMlZxZFY5UzVNK0RoUTAxSWlRK0tKT1VnRkFDZ2ViN0RXdDBOY1pTU0cxQWR2Q0FNQUdMeDFSQlptaEoxUjN0R1BLenoxUk93bHhZU0dlNnpwMVNldFpWTFcycitOMy9na2FGUkNmYmxVaGtFR0dNOWg3QldWUGliQzhIYlFYYkNXdGJxVGV4Mk1vRnhjNUtNQUlTU3Q0c2VGbHNmTUpQalIxU0Vnbnp2WStETEIyNHRXWEFKZVNOWVBhcmc2c29zSHRoMkFsbExiYml1Mmk5UGNkRXhFZUtOdVJrRjdCUlU2RHF1SEdOa1dBYTR0V2JuWENnNkFjc1BhUUFqVVlKbDArQ25tNmtLMk1LL1A0a3Fldlk5dDh1b1lzZjVuTnFCTjJwS05YUDZya09WbndoOXQ1Q0VlQU5tMFdlZ01KRHdvWHNVTnBMWm4zdz09IiwibWFjIjoiZWNjOGVlNjEwZDIxNTA2NWM1MzUzMjc4NDQxYjBmMDQwNGFkM2I1OGVjZDU2MTUxZWU4ZDI5NDQxZDM4ZjM5MCIsInRhZyI6IiJ9; XSRF-TOKEN=eyJpdiI6InBFY1NOc0p3Z0RwMDhUVUNVZlIvTVE9PSIsInZhbHVlIjoic003djZvZk5UWStnNlB6cmxucERGMHU4V3FpMWpYdi9XZ3h1djhuOWtqdTRrZDg2aUF4dUxhYkdXK2hNNThyWGhzM3pKa0hVUkxKMnhXVHlJWmlQclJwMk5JUkVCdThmaXVTajBkdXBWUmJIV2U2aHErK2JOYll5bjUrRFAyb2siLCJtYWMiOiJmZmFiOTg0YjY5NDYyZGI2NmYyOTc4ZWYyZDczNWMwNWY3ODQyZWIyZDBiNTQ5ZmU3NmYzYmRjYzFjMmZhNTE5IiwidGFnIjoiIn0%3D; deenverse_session=eyJpdiI6IjdYMnBZRmtIWlhLek5FejRNcXpZSUE9PSIsInZhbHVlIjoiNEdBUUpYOXIxdk9ZMjI1Z1dlNGFaUHpMbGtxRitGcllWK1gyRkNRNGxwZnR6cHlXVUNRNCtRR2tKNjBoa1BZcEZWcURsdlM0K2lvZUNpYW5RNWdSRUYwejNlRml2clJUUjhQUTZmNXRjeWJHeklQMS9hSWJGTDdZRDNiTS9GSVkiLCJtYWMiOiJlYTM2NjNlZjlkYjhlYzg5OWQ2NGZiM2IzZjA2NmQ5MWYxNjBjMjY2YzNhYjhlNTFjNzkxYWY0Y2QzYjIxYzI0IiwidGFnIjoiIn0%3D'
    };
    var request = http.MultipartRequest(
        'POST', Uri.parse('${AppConstants.BASE_URL}/api/updateLatLong'));
    request.fields.addAll({
      'lat': "$lat",
      'lng': "$lng",
    });
    print("asdjhjahsdasgd ${request.fields}");
    request.headers.addAll(headers);
    http.StreamedResponse response = await request.send();
    if (response.statusCode == 200) {
      print(await response.stream.bytesToString());
    } else {
      print(response.reasonPhrase);
    }
  }

// Get Prayer Owakt Function
  prayerNameAndTimes() {
    // Get Cuttent Time Variable =====>
    String currentTime = DateFormat.Hms().format(DateTime.now());
    // print("currentTime========> $currentTime");
    //18:15:56
    var finalCurrentTime = DateTime.parse('2000-01-01 $currentTime');
    var apiwaktTime = prayerTimeModel!.data!;
    DateTime prayerTime(String? value) =>
        DateConverter.parsePrayerTimeOnBaseDate(value ?? '');
    if (finalCurrentTime.isBefore(prayerTime(apiwaktTime.fajrStart))) {
      currentWaqtName.value = "fajr".tr;
      currentWaktTime.value = apiwaktTime.fajrStart.toString();
    } else if (finalCurrentTime.isBefore(prayerTime(apiwaktTime.sunrise))) {
      currentWaqtName.value = "sunrise".tr;
      currentWaktTime.value = apiwaktTime.sunrise.toString();
    } else if (finalCurrentTime.isBefore(prayerTime(apiwaktTime.zuhrStart))) {
      currentWaqtName.value =
          DateTime.now().weekday == DateTime.friday ? "jumuah".tr : "dhuhr".tr;
      currentWaktTime.value = apiwaktTime.zuhrStart.toString();
    } else if (finalCurrentTime.isBefore(prayerTime(apiwaktTime.asrStart))) {
      currentWaqtName.value = "asr".tr;
      currentWaktTime.value = apiwaktTime.asrStart.toString();
    } else if (finalCurrentTime.isBefore(prayerTime(apiwaktTime.maghribStart))) {
      currentWaqtName.value = "magrib".tr;
      currentWaktTime.value = apiwaktTime.maghribStart.toString();
    } else if (finalCurrentTime.isBefore(prayerTime(apiwaktTime.ishaStart))) {
      currentWaqtName.value = "isha".tr;
      currentWaktTime.value = apiwaktTime.ishaStart.toString();
    } else if (finalCurrentTime.isAfter(prayerTime(apiwaktTime.fajrStart))) {
      currentWaqtName.value = "fajr".tr;
      currentWaktTime.value = apiwaktTime.fajrStart.toString();
    }
  }

  RxBool isCityListLoading = false.obs;
  CityesModel? cityModelData;

  Future<void> cityCategoryListData() async {
    try {
      isCityListLoading(true);
      update();

      final response = await apiClient.getData(
        AppConstants.CITY_LIST,
      );

      if (response.statusCode == 200) {
        cityModelData = CityesModel.fromJson(response.body);
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching data: $e");
      }
    } finally {
      isCityListLoading(false);
      update();
    }
  }

// 12 or 24 hour format

  RxBool is24HourFormat = false.obs;

  Future<void> loadSwitchValue() async {
    final prefs = await SharedPreferences.getInstance();
    is24HourFormat.value = prefs.getBool('is24HrFormat') ?? false;
  }

  Future<void> updateSwitchValue(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is24HrFormat', value);
    is24HourFormat.value = value;
  }

  Future<void> saveSwitchValue(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is24HrFormat', value);
    is24HourFormat.value = value;
  }
}
