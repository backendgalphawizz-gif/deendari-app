import 'dart:async';
import 'dart:convert';
import 'package:deenverse/util/api_services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../helper/auth_service.dart';
import '../util/schedule_helper.dart';
import '../util/shard_prefrences.dart';
import '../util/app_constants.dart';

class BannerModel {
  final int id;
  final String title;
  final String image;
  final String? link;
  final String type;
  final bool isActive;
  final DateTime? publishAt;
  final DateTime? expireAt;
  final List<ScheduleSlot> schedules;

  BannerModel({
    required this.id,
    required this.title,
    required this.image,
    this.link,
    required this.type,
    this.isActive = true,
    this.publishAt,
    this.expireAt,
    this.schedules = const [],
  });

  /// Parses a server date-time. Strings with a timezone (Z / +05:30) are
  /// converted to device local time; strings without one are treated as
  /// device local time.
  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    final str = raw.toString().trim();
    if (str.isEmpty || str.toLowerCase() == 'null') return null;
    final parsed = DateTime.tryParse(str);
    return parsed?.toLocal();
  }

  static dynamic _firstOf(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      final v = json[k];
      if (v != null && v.toString().trim().isNotEmpty) return v;
    }
    return null;
  }

  /// [now] is the IST wall-clock (see `schedule_helper.dart`). The server has
  /// already checked the overall date range, so only the active flag and the
  /// schedule slots are evaluated here.
  bool isVisibleNow(DateTime now) =>
      isActive && isScheduleActive(schedules, now);

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    // is_active can be bool (true/false) or int (1/0). When the key is
    // absent the server only returns active items, so default to true.
    final activeRaw = json['is_active'];
    final bool active = activeRaw == null ||
        activeRaw == true ||
        activeRaw == 1 ||
        activeRaw == '1';
    final imageUrlRaw = json['image_url'] ?? json['image'];
    final imageUrl = imageUrlRaw?.toString() ?? '';

    return BannerModel(
      id: json['id'] ?? 0,
      title: json['title']?.toString() ?? '',
      image: imageUrl,
      link: json['link']?.toString(),
      type: json['type']?.toString() ?? '',
      isActive: active,
      publishAt: _parseDate(_firstOf(json, [
        'publish_at',
        'publish_date',
        'published_at',
        'start_at',
        'start_date',
      ])),
      expireAt: _parseDate(_firstOf(json, [
        'expire_at',
        'expiry_date',
        'expires_at',
        'expired_at',
        'end_at',
        'end_date',
      ])),
      schedules: parseSchedules(json['schedules']),
    );
  }
}

class TodayDuaModel {
  final int id;
  final String enShortName;
  final String enFullName;
  final String arShortName;
  final String arFullName;
  final String type; // "text" or "image"
  final String? image; // image URL when type == "image"
  final List<ScheduleSlot> schedules;

  TodayDuaModel({
    required this.id,
    required this.enShortName,
    required this.enFullName,
    required this.arShortName,
    required this.arFullName,
    this.type = 'text',
    this.image,
    this.schedules = const [],
  });

  /// [now] is the IST wall-clock (see `schedule_helper.dart`).
  bool isVisibleNow(DateTime now) => isScheduleActive(schedules, now);

  factory TodayDuaModel.fromJson(Map<String, dynamic> json) => TodayDuaModel(
        id: json['id'] ?? 0,
        enShortName: json['en_short_name'] ?? '',
        enFullName: json['en_full_name'] ?? '',
        arShortName: json['ar_short_name'] ?? '',
        arFullName: json['ar_full_name'] ?? '',
        type: json['type']?.toString() ?? 'text',
        image: json['image']?.toString().isNotEmpty == true
            ? json['image'].toString()
            : null,
        schedules: parseSchedules(json['schedules']),
      );
}

class AnnouncementModel {
  final int id;
  final String title;
  final String description;
  final String? imageUrl;
  final String categoryName;
  final String type;
  final List<ScheduleSlot> schedules;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.categoryName,
    required this.type,
    this.schedules = const [],
  });

  /// [now] is the IST wall-clock (see `schedule_helper.dart`).
  bool isVisibleNow(DateTime now) => isScheduleActive(schedules, now);

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    final imageUrl = json['image_url']?.toString().isNotEmpty == true
        ? json['image_url']?.toString()
        : json['image']?.toString();
    final category = json['category'];
    return AnnouncementModel(
      id: json['id'] ?? 0,
      type: json['type']?.toString() ?? 'text',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imageUrl: imageUrl,
      categoryName: category != null ? category['name']?.toString() ?? '' : '',
      schedules: parseSchedules(json['schedules']),
    );
  }
}

class AdvertisementModel {
  final int id;
  final String title;
  final String mediaUrl;
  final String? link;
  final bool isActive;
  final List<ScheduleSlot> schedules;

  AdvertisementModel({
    required this.id,
    required this.title,
    required this.mediaUrl,
    this.link,
    this.isActive = true,
    this.schedules = const [],
  });

  /// [now] is the IST wall-clock (see `schedule_helper.dart`).
  bool isVisibleNow(DateTime now) =>
      isActive && isScheduleActive(schedules, now);

  factory AdvertisementModel.fromJson(Map<String, dynamic> json) {
    final activeRaw = json['is_active'];
    final bool active = activeRaw == null ||
        activeRaw == true ||
        activeRaw == 1 ||
        activeRaw == '1';
    final media = (json['media_url'] ??
            json['media'] ??
            json['image'] ??
            json['photo'] ??
            '')
        .toString();

    return AdvertisementModel(
      id: json['id'] ?? 0,
      title: json['title']?.toString() ?? '',
      mediaUrl: media,
      link: json['link']?.toString(),
      isActive: active,
      schedules: parseSchedules(json['schedules']),
    );
  }
}

class HomeController extends GetxController with WidgetsBindingObserver {
  // ── Raw lists: the full server data (all ACTIVE items inside their overall
  // date range). Use the visible* getters in the UI. ──────────────────────
  RxList<BannerModel> mainBanners = <BannerModel>[].obs;
  RxList<BannerModel> subBanners = <BannerModel>[].obs;
  RxList<TodayDuaModel> duaList = <TodayDuaModel>[].obs;
  RxList<AnnouncementModel> announcements = <AnnouncementModel>[].obs;
  RxList<AdvertisementModel> advertisements = <AdvertisementModel>[].obs;

  /// First visible dua, kept for FullDuaScreen compatibility.
  Rxn<TodayDuaModel> todayDua = Rxn<TodayDuaModel>();

  // ── Server clock ────────────────────────────────────────────────────────
  /// serverTime - deviceTime, refreshed from `server_time` on every response.
  Duration serverOffset = Duration.zero;

  /// Current server instant (device clock corrected by [serverOffset]).
  DateTime get nowServer => DateTime.now().add(serverOffset);

  /// Server time as an IST (+05:30) wall-clock; independent of the phone's
  /// timezone. This is what the schedule checks compare against.
  DateTime get nowIst => toIstWallClock(nowServer);

  void _syncServerTime(dynamic body) {
    if (body is! Map) return;
    final raw = body['server_time'] ?? body['now'];
    if (raw == null) return;
    final serverTime = DateTime.tryParse(raw.toString());
    if (serverTime == null) return;
    serverOffset = serverTime.difference(DateTime.now());
  }

  // ── Visible (schedule-filtered) lists ───────────────────────────────────
  /// Bumped whenever visibility may have changed so Obx widgets rebuild.
  final Rx<DateTime> tick = DateTime.now().obs;

  List<T> _visible<T>(
      List<T> raw, bool Function(T item, DateTime now) isVisible) {
    tick.value; // register dependency for Obx
    raw.length; // register dependency on the RxList
    final now = nowIst;
    return raw.where((e) => isVisible(e, now)).toList();
  }

  List<BannerModel> get visibleMainBanners =>
      _visible<BannerModel>(mainBanners, (b, now) => b.isVisibleNow(now));

  List<BannerModel> get visibleSubBanners =>
      _visible<BannerModel>(subBanners, (b, now) => b.isVisibleNow(now));

  List<AnnouncementModel> get visibleAnnouncements => _visible<
      AnnouncementModel>(announcements, (a, now) => a.isVisibleNow(now));

  List<TodayDuaModel> get visibleDuas =>
      _visible<TodayDuaModel>(duaList, (d, now) => d.isVisibleNow(now));

  List<AdvertisementModel> get visibleAdvertisements => _visible<
      AdvertisementModel>(advertisements, (a, now) => a.isVisibleNow(now));

  Timer? _changeTimer;
  Timer? _fallbackTimer;

  void _bumpTick() {
    tick.value = DateTime.now();
    final first = visibleDuas;
    todayDua.value = first.isEmpty ? null : first.first;
  }

  /// Earliest moment (IST wall-clock) at which any item may appear/disappear.
  DateTime? _earliestChange() {
    DateTime? best;
    void consider(List<ScheduleSlot> slots) {
      final next = nextScheduleChange(slots, nowIst);
      if (next != null && (best == null || next.isBefore(best!))) best = next;
    }

    for (final b in mainBanners) {
      consider(b.schedules);
    }
    for (final b in subBanners) {
      consider(b.schedules);
    }
    for (final a in announcements) {
      consider(a.schedules);
    }
    for (final d in duaList) {
      consider(d.schedules);
    }
    for (final a in advertisements) {
      consider(a.schedules);
    }
    return best;
  }

  /// (Re)arms the single timer that fires at the next visibility change.
  void _rescheduleNextChange() {
    _changeTimer?.cancel();
    _changeTimer = null;
    final next = _earliestChange();
    if (next == null) return;
    var delay = next.difference(nowIst) + const Duration(seconds: 1);
    if (delay.isNegative) delay = const Duration(seconds: 1);
    _changeTimer = Timer(delay, () {
      _bumpTick();
      _rescheduleNextChange();
    });
  }

  /// Called after any list changed.
  void _onDataChanged() {
    _bumpTick();
    _rescheduleNextChange();
  }

  RxBool isLoadingMain = false.obs;
  RxBool isLoadingDua = false.obs;
  RxBool isLoadingSub = false.obs;
  RxBool isLoadingAnnouncements = false.obs;
  RxBool isLoadingAds = false.obs;

  /// True while the initial batch of ALL home data is being fetched in parallel
  RxBool isLoadingAll = true.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _fetchAll();
    // Fallback: re-evaluate visibility every minute.
    _fallbackTimer =
        Timer.periodic(const Duration(seconds: 60), (_) => _bumpTick());
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _changeTimer?.cancel();
    _fallbackTimer?.cancel();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _bumpTick();
      _rescheduleNextChange();
      refreshAll(silent: true);
    }
  }

  /// Fetch everything in parallel so the whole screen loads at once
  Future<void> _fetchAll({bool silent = false}) async {
    if (!silent) isLoadingAll(true);
    await Future.wait([
      fetchMainBanners(),
      fetchSubBanners(),
      fetchTodayDua(),
      fetchAnnouncements(),
      fetchAdvertisements(),
    ]);
    if (!silent) isLoadingAll(false);
  }

  /// Public method so HomeScreen can trigger a full refresh.
  /// [silent] skips the full-screen loading state (used on app resume).
  Future<void> refreshAll({bool silent = false}) => _fetchAll(silent: silent);

  String get _token => SharedPre.getValue(SharedPre.userToken) ?? '';

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',
      };

  Future<void> fetchMainBanners() async {
    try {
      isLoadingMain(true);
      final token = _token;
      print('fetchMainBanners token: $token');
      final response = await http.get(
        Uri.parse('${AppConstants.BASE_URL}/api/banners/main'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      );
      print('fetchMainBanners status: ${response.statusCode}');
      print('fetchMainBanners body: ${response.body}');
      if (AuthService.checkHttpResponse(response)) return;
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _syncServerTime(data);
        final rawList = data['data'];
        if (rawList != null && rawList is List && rawList.isNotEmpty) {
          final list = rawList.map((e) => BannerModel.fromJson(e)).toList();
          mainBanners.assignAll(list);
          print('fetchMainBanners loaded: ${list.length} banners');
        } else {
          mainBanners.clear();
          print('fetchMainBanners: empty or null data');
        }
        _onDataChanged();
      } else {
        print(
            'fetchMainBanners failed: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      print('fetchMainBanners error: $e');
    } finally {
      isLoadingMain(false);
    }
  }

  Future<void> fetchSubBanners() async {
    try {
      isLoadingSub(true);
      final token = _token;
      final response = await http.get(
        Uri.parse('${AppConstants.BASE_URL}/api/banners/sub'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      );
      print('fetchSubBanners status: ${response.statusCode}');
      if (AuthService.checkHttpResponse(response)) return;
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _syncServerTime(data);
        final rawList = data['data'];
        if (rawList != null && rawList is List && rawList.isNotEmpty) {
          final list = rawList.map((e) => BannerModel.fromJson(e)).toList();
          subBanners.assignAll(list);
          print('fetchSubBanners loaded: ${list.length} banners');
        } else {
          subBanners.clear();
        }
        _onDataChanged();
      }
    } catch (e) {
      print('fetchSubBanners error: $e');
    } finally {
      isLoadingSub(false);
    }
  }

  Future<void> fetchAnnouncements() async {
    try {
      isLoadingAnnouncements(true);
      final response = await http.get(
        Uri.parse('${AppConstants.BASE_URL}/api/announcements'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          if (_token.isNotEmpty) 'Authorization': 'Bearer $_token',
        },
      );

      print('fetchAnnouncements status: ${response.statusCode}');
      print('fetchAnnouncements body: ${response.body}');
      if (AuthService.checkHttpResponse(response)) return;
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _syncServerTime(data);
        final rawList = data['data'];
        if (rawList != null && rawList is List && rawList.isNotEmpty) {
          final list = rawList
              .map<AnnouncementModel>((e) => AnnouncementModel.fromJson(e))
              .toList();
          announcements.assignAll(list);
          print('fetchAnnouncements loaded: ${list.length} items');
        } else {
          announcements.clear();
          print('fetchAnnouncements: no active announcements');
        }
        _onDataChanged();
      } else {
        print(
            'fetchAnnouncements failed: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      print('fetchAnnouncements error: $e');
    } finally {
      isLoadingAnnouncements(false);
    }
  }

  Future<void> fetchTodayDua() async {
    try {
      isLoadingDua(true);
      final response = await http.get(
        Uri.parse('${AppConstants.BASE_URL}/api/dua-today'),
        headers: {
          'Authorization': 'Bearer $_token',
        },
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _syncServerTime(data);
        var raw = data['data'];
        if (raw is List && raw.isNotEmpty) {
          // Store all duas in list
          final list = raw
              .map((e) => TodayDuaModel.fromJson(e as Map<String, dynamic>))
              .toList();
          duaList.assignAll(list);
        } else if (raw is Map<String, dynamic>) {
          // Single object fallback
          duaList.assignAll([TodayDuaModel.fromJson(raw)]);
        } else {
          // Empty / null data: drop stale duas
          duaList.clear();
        }
        // todayDua (first visible dua) is synced in _onDataChanged
        _onDataChanged();
      }
    } catch (e) {
      print('fetchTodayDua error: $e');
    } finally {
      isLoadingDua(false);
    }
  }

  Future<void> fetchAdvertisements() async {
    try {
      isLoadingAds(true);
      final response = await http.get(
        Uri.parse('${AppConstants.BASE_URL}/api/getAdv'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          if (_token.isNotEmpty) 'Authorization': 'Bearer $_token',
        },
      );
      if (AuthService.checkHttpResponse(response)) return;
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _syncServerTime(data);
        final rawList = data['data'];
        if (rawList != null && rawList is List && rawList.isNotEmpty) {
          final list = rawList
              .map<AdvertisementModel>(
                  (e) => AdvertisementModel.fromJson(e as Map<String, dynamic>))
              .where((a) => a.mediaUrl.trim().isNotEmpty)
              .toList();
          advertisements.assignAll(list);
          print('fetchAdvertisements loaded: ${list.length} ads');
        } else {
          advertisements.clear();
          print('fetchAdvertisements: empty or null data');
        }
        _onDataChanged();
      } else {
        print(
            'fetchAdvertisements failed: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      print('fetchAdvertisements error: $e');
    } finally {
      isLoadingAds(false);
    }
  }
}
