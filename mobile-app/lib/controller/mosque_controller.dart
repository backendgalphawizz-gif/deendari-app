import 'dart:convert';
import 'dart:io';

import 'package:deenverse/util/app_data.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:deenverse/view/base/custom_snackbar.dart';

import '../data/model/mosque_model.dart';
import '../data/model/response/MosqueTimeModel.dart';
import '../helper/auth_service.dart';
import '../util/app_constants.dart';
import '../util/shard_prefrences.dart';
import '../widgets/ToastMessages.dart';

class MosqueController extends GetxController {
  RxBool isLoading = true.obs;

  /// Full unfiltered list returned by API
  RxList<MosqueModel> mosqueList = <MosqueModel>[].obs;

  /// Filtered list shown in UI — updated whenever filters change
  RxList<MosqueModel> filteredList = <MosqueModel>[].obs;

  Rxn<MosqueModel> favoriteMosque = Rxn<MosqueModel>();

  // ── Active filter state ────────────────────────────────────────────────────
  RxString searchQuery = ''.obs;
  RxString cityFilter = ''.obs;
  RxString trustNameFilter = ''.obs;
  RxString donationTypeFilter = ''.obs;

  // ── Derived filter options (populated from loaded list) ───────────────────
  RxList<String> availableCities = <String>[].obs;
  RxList<String> availableTrustNames = <String>[].obs;
  RxList<String> availableDonationTypes = <String>[].obs;

  // Prevent duplicate/detail flood and repeated error snackbars
  final Set<int> _detailFetchInProgress = <int>{};
  final Map<int, DateTime> _lastDetailErrorShownAt = <int, DateTime>{};
  final Duration _detailErrorCooldown = const Duration(seconds: 5);

  @override
  void onInit() {
    super.onInit();
    print("dhjhd ${globalLatitude} ${globalLongitude}");
    fetchFavoriteMosque();

    // Re-apply filters whenever any filter value changes
    ever(searchQuery, (_) => _applyFilters());
    ever(cityFilter, (_) => _applyFilters());
    ever(trustNameFilter, (_) => _applyFilters());
    ever(donationTypeFilter, (_) => _applyFilters());
    ever(mosqueList, (_) {
      _updateFilterOptions();
      _applyFilters();
    });
  }

  var lat;
  var lng;

  String? lastTrustId;
  double? lastFetchLat;
  double? lastFetchLng;
  bool isFetching = false;

  String? lastSearchQuery;

  // ── Filter helpers ─────────────────────────────────────────────────────────

  void setSearchQuery(String q) => searchQuery.value = q;
  void setCityFilter(String c) => cityFilter.value = c;
  void setTrustNameFilter(String t) => trustNameFilter.value = t;
  void setDonationTypeFilter(String d) => donationTypeFilter.value = d;

  void clearAllFilters() {
    searchQuery.value = '';
    cityFilter.value = '';
    trustNameFilter.value = '';
    donationTypeFilter.value = '';
  }

  bool get hasActiveFilters =>
      searchQuery.value.isNotEmpty ||
      cityFilter.value.isNotEmpty ||
      trustNameFilter.value.isNotEmpty ||
      donationTypeFilter.value.isNotEmpty;

  void _applyFilters() {
    filteredList.value = mosqueList
        .where((m) => m.matchesFilters(
              searchQuery: searchQuery.value,
              cityFilter: cityFilter.value,
              trustNameFilter: trustNameFilter.value,
              donationTypeFilter: donationTypeFilter.value,
            ))
        .toList();
  }

  void _updateFilterOptions() {
    final cities = <String>{};
    final trustNames = <String>{};
    final donationTypes = <String>{};

    for (final m in mosqueList) {
      if (m.city != null && m.city.toString().trim().isNotEmpty) {
        cities.add(m.city.toString().trim());
      }
      trustNames.addAll(m.trustNames);
      donationTypes.addAll(m.donationTypes);
    }

    availableCities.value = cities.toList()..sort();
    availableTrustNames.value = trustNames.toList()..sort();
    availableDonationTypes.value = donationTypes.toList()..sort();
  }

  // ── API ────────────────────────────────────────────────────────────────────

  Future<void> fetchMosques({
    double? lat,
    double? lng,
    String? trustId,
    String? search,
    int retryCount = 0,
  }) async {
    if (isFetching &&
        lastFetchLat == lat &&
        lastFetchLng == lng &&
        lastTrustId == trustId &&
        lastSearchQuery == search) {
      return;
    }

    const int maxRetries = 1;
    if (trustId != null) {
      lastTrustId = trustId;
    } else if (lastTrustId != null) {
      trustId = lastTrustId;
    }

    lastFetchLat = lat;
    lastFetchLng = lng;
    lastSearchQuery = search;

    try {
      isFetching = true;
      isLoading.value = true;
      final token = await SharedPre.getStringValue(SharedPre.userToken);

      String url =
          "${AppConstants.BASE_URL}/api/listMosque?latitude=$lat&longitude=$lng";
      if (trustId != null && trustId.toString().isNotEmpty && trustId != '0') {
        url += "&trust_type=$trustId";
      }
      // NOTE: search param sent to API is optional — we also do client-side filtering
      if (search != null && search.trim().isNotEmpty) {
        url += "&search=${Uri.encodeComponent(search.trim())}";
      }

      print("fetchMosques url: $url");
      final uri = Uri.parse(url);
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );
      if (AuthService.checkHttpResponse(response)) return;
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['status'] == true) {
          final List list = jsonData['data'];
          mosqueList.value = list
              .map((e) => MosqueModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } else if (response.statusCode == 429) {
        if (retryCount < maxRetries) {
          await Future.delayed(const Duration(seconds: 3));
          await fetchMosques(
            lat: lat,
            lng: lng,
            trustId: trustId,
            search: search,
            retryCount: retryCount + 1,
          );
        }
      } else {
        showCustomSnackBarWithTitle(
            "Error", "Failed to load mosques (${response.statusCode})");
      }
    } catch (e) {
      // silent
    } finally {
      isFetching = false;
      isLoading.value = false;
    }
  }

  Future<void> fetchFavoriteMosque() async {
    try {
      String? token = await SharedPre.getStringValue(SharedPre.userToken);
      if (token.isEmpty) return;

      final uri = Uri.parse('${AppConstants.BASE_URL}/api/favorite');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (AuthService.checkHttpResponse(response)) return;
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['favorite'] != null) {
          favoriteMosque.value = MosqueModel.fromJson(jsonData['favorite']);
        } else {
          favoriteMosque.value = null;
        }
      } else {
        print("Failed to fetch favorite mosque: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching favorite mosque: $e");
    }
  }

  Future<void> toggleFavorite(int mosqueId) async {
    try {
      String? token = await SharedPre.getStringValue(SharedPre.userToken);
      if (token.isEmpty) {
        showCustomSnackBarWithTitle("Auth Error", "User token not found");
        return;
      }

      final uri = Uri.parse(
          '${AppConstants.BASE_URL}/api/favorite?mosque_id=$mosqueId');
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        ToastMessage.show(jsonData['message']);

        if (jsonData['favorite'] != null) {
          favoriteMosque.value = MosqueModel.fromJson(jsonData['favorite']);
        } else {
          favoriteMosque.value = null;
        }
      } else {
        ToastMessage.show("Failed to update favorite");
      }
    } catch (e) {
      print("Error toggling favorite: $e");
    }
  }

  var isAdding = false.obs;

  Future<bool> addMosque({
    required String name,
    required String address,
    required String city,
    required String latitude,
    required String longitude,
    required String phone,
    required String description,
    required String Fajr,
    required String Dhuhr,
    required String Asr,
    required String Maghrib,
    required String Isha,
    required File? image,
  }) async {
    isAdding(true);
    final uri = Uri.parse("${AppConstants.BASE_URL}/api/addMosque");

    try {
      String token = await SharedPre.getStringValue(SharedPre.userToken);
      if (token.isEmpty) {
        showCustomSnackBarWithTitle("Auth Error", "User token not found");
        return false;
      }
      var request = http.MultipartRequest('POST', uri);
      request.fields['name'] = name;
      request.fields['address'] = address;
      request.fields['city'] = city;
      request.fields['latitude'] = latitude;
      request.fields['longitude'] = longitude;
      request.fields['phone'] = phone;
      request.fields['description'] = description;
      request.fields['Isha'] = Isha;
      request.fields['Maghrib'] = Maghrib;
      request.fields['Asr'] = Asr;
      request.fields['Dhuhr'] = Dhuhr;
      request.fields['Fajr'] = Fajr;
      if (image != null) {
        request.files
            .add(await http.MultipartFile.fromPath('image', image.path));
      }
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data["status"] == true) {
        ToastMessage.show(data['message']);
        Get.back();
        await fetchMosques(
            lat: double.parse(latitude), lng: double.parse(longitude));
        return true;
      } else {
        ToastMessage.show(data['message'] ?? "Something went wrong");
        return false;
      }
    } catch (e) {
      showCustomSnackBarWithTitle("Error", "Exception: $e");
      return false;
    } finally {
      isAdding(false);
    }
  }

  bool? isRequest;
  bool? isApproved;
  int? showPrayerTime;

  Future<MosqueModel?> fetchMosqueDetail(int mosqueId) async {
    final uri =
        Uri.parse("${AppConstants.BASE_URL}/api/detail-Mosque/$mosqueId");
    print('degjfg:_____${uri}______');

    if (_detailFetchInProgress.contains(mosqueId)) {
      print('fetchMosqueDetail: already fetching $mosqueId, skipping');
      return null;
    }
    _detailFetchInProgress.add(mosqueId);

    try {
      final token = await SharedPre.getStringValue(SharedPre.userToken);

      if (token.isEmpty) {
        showCustomSnackBarWithTitle("Auth Error", "User token not found");
        return null;
      }

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['status'] == true) {
          final fullData = jsonData['data'] as Map<String, dynamic>;
          isRequest = fullData['is_request'];
          isApproved = fullData['is_approved'];
          showPrayerTime = fullData['show_prayer_time'];
          return MosqueModel.fromJson(fullData);
        } else {
          final msg = (jsonData['message'] ?? "No data found").toString();
          final lower = msg.toLowerCase();

          if (lower.contains('data not found') || lower.contains('no data')) {
            print('fetchMosqueDetail: server returned no data for $mosqueId');
            return null;
          }

          final lastShown = _lastDetailErrorShownAt[mosqueId];
          final now = DateTime.now();
          if (lastShown == null ||
              now.difference(lastShown) > _detailErrorCooldown) {
            _lastDetailErrorShownAt[mosqueId] = now;
            showCustomSnackBarWithTitle("Error", msg);
          }
        }
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        AuthService.handleUnauthorized();
      } else {
        showCustomSnackBarWithTitle(
            "Error", "Failed to load detail (${response.statusCode})");
      }
    } catch (e) {
      final lastShown = _lastDetailErrorShownAt[mosqueId];
      final now = DateTime.now();
      if (lastShown == null ||
          now.difference(lastShown) > _detailErrorCooldown) {
        _lastDetailErrorShownAt[mosqueId] = now;
        showCustomSnackBarWithTitle("Error", "Exception: $e");
      }
    } finally {
      _detailFetchInProgress.remove(mosqueId);
    }

    return null;
  }

  Future<MosqueTimeModel?> fetchMosqueTime({
    required int mosqueId,
    required String date,
  }) async {
    final uri = Uri.parse(
      "${AppConstants.BASE_URL}/api/get-mosque-prayer-time",
    );

    try {
      final token = await SharedPre.getStringValue(SharedPre.userToken);
      if (token.isEmpty) {
        showCustomSnackBarWithTitle("Auth Error", "User token not found");
        return null;
      }
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: {
          'mosque_id': mosqueId.toString(),
          'date': date,
        },
      );
      print("get time pararar ${date}");
      print("get time ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['status'] == true) {
          return MosqueTimeModel.fromJson(jsonData);
        } else {
          showCustomSnackBarWithTitle(
              "Error", jsonData['message'] ?? "No data found");
        }
      } else {
        showCustomSnackBarWithTitle("Error", "Failed to load detail");
      }
    } catch (e) {
      showCustomSnackBarWithTitle("Error", "Exception: $e");
    }

    return null;
  }
}
