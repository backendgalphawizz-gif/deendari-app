import 'dart:async';
import 'dart:ui' as ui;
import 'package:intl/date_symbol_data_local.dart';
import 'package:deenverse/controller/home_controller.dart';
import 'package:deenverse/controller/notification_controller.dart';
import 'package:deenverse/controller/package_prayer_time_controller.dart';
import 'package:deenverse/controller/quran_settings_controller.dart';
import 'package:deenverse/helper/route_helper.dart';
import 'package:deenverse/helper/salat_waqt_service.dart';
import 'package:deenverse/util/images.dart';
import 'package:deenverse/view/screens/calender/calender_screen.dart';
import 'package:deenverse/view/screens/compass/compass_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

import '../../../controller/edit_profile_controller.dart';
import '../../../controller/subscription_controller.dart';
import '../../../data/repository/subcription_repo.dart';
import '../nearby_mosque/donationpayment_screen.dart';
import '../nearby_mosque/dua_screen.dart';
import '../nearby_mosque/membership_payment.dart';

// Brand colors
const Color _kGreen = Color(0xFF065B24);
const Color _kGold = Color(0xFFD79207);

/// When true, home prayer card shows demo multi-masjid slides if API
/// favourite/membership lists are empty (for UI / auto-slide testing).
const bool _kUseDemoMasjidSlider = true;

List<_MasjidCardData> _demoMasjidCards() => const [
      _MasjidCardData(
        title: 'Jama Masjid Bhopal',
        subtitle: 'Bhopal',
        address: 'Near Iqbal Maidan, Bhopal',
        fajr: '5:15 AM',
        dhuhr: '1:05 PM',
        asr: '4:45 PM',
        maghrib: '6:32 PM',
        isha: '8:00 PM',
        isFavourite: true,
      ),
      _MasjidCardData(
        title: 'Taj-ul-Masajid',
        subtitle: 'Bhopal',
        address: 'Shahjehanabad, Bhopal',
        fajr: '5:20 AM',
        dhuhr: '1:10 PM',
        asr: '4:50 PM',
        maghrib: '6:35 PM',
        isha: '8:05 PM',
        isFavourite: false,
      ),
      _MasjidCardData(
        title: 'Moti Masjid',
        subtitle: 'Bhopal',
        address: 'Fort Area, Bhopal',
        fajr: '5:18 AM',
        dhuhr: '1:08 PM',
        asr: '4:48 PM',
        maghrib: '6:33 PM',
        isha: '8:02 PM',
        isFavourite: false,
      ),
    ];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final EditProfileController editProfileController =
      Get.put(EditProfileController());
  late final HomeController homeController;

  final PageController _bannerPageController = PageController();
  int _currentBannerPage = 0;
  Timer? _bannerRotationTimer;

  final PageController _subBannerPageController = PageController();
  Timer? _subBannerRotationTimer;

  int _currentAdIndex = 0;
  bool _isAdVisible = true;
  final Set<int> _dismissedAdIds = <int>{};
  Timer? _adRotationTimer;

  final SubscriptionController subscriptionController =
      Get.put(SubscriptionController(subscriptionRepo: SubscriptionRepo()));

  @override
  void initState() {
    super.initState();
    // Always get or create HomeController
    homeController = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController());
    // Non-home data (profile, prayer time, etc.)
    _loadData();
    _startBannerRotations();
    _startAdRotation();
  }

  /// Live ads after schedule filter, minus ones the user closed this session.
  List<AdvertisementModel> get _visibleAds {
    return homeController.visibleAdvertisements
        .where((a) => !_dismissedAdIds.contains(a.id))
        .toList();
  }

  List<BannerModel> _visibleBanners(List<BannerModel> source) {
    return source.where((b) => b.image.toString().trim().isNotEmpty).toList();
  }

  /// When the visible list shrinks (schedule change) the current page can be
  /// out of range; jump back to page 0 after the frame.
  void _resetPagerIfOutOfRange(PageController controller, int length,
      {VoidCallback? onReset}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final page = controller.hasClients ? (controller.page?.round() ?? 0) : 0;
      final outOfRange = page >= length || page < 0;
      if (outOfRange && controller.hasClients) controller.jumpToPage(0);
      if (onReset != null && _currentBannerPage >= length) {
        setState(onReset);
      }
    });
  }

  void _startBannerRotations() {
    _bannerRotationTimer?.cancel();
    _bannerRotationTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _advanceBannerPage(
        _bannerPageController,
        _visibleBanners(homeController.visibleMainBanners).length,
      );
    });

    _subBannerRotationTimer?.cancel();
    _subBannerRotationTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _advanceBannerPage(
        _subBannerPageController,
        _visibleBanners(homeController.visibleSubBanners).length,
      );
    });
  }

  /// Moves to the next page using the controller's live page, so a rebuild
  /// cannot leave the stored index behind and stall the slider.
  void _advanceBannerPage(PageController controller, int pageCount) {
    if (!mounted || pageCount <= 1 || !controller.hasClients) return;
    final position = controller.position;
    if (!position.hasContentDimensions || position.viewportDimension == 0) {
      return;
    }
    final current = controller.page?.round() ?? 0;
    if (current < 0 || current >= pageCount) {
      controller.jumpToPage(0);
      return;
    }
    final nextPage = (current + 1) % pageCount;
    controller.animateToPage(
      nextPage,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _bannerRotationTimer?.cancel();
    _subBannerRotationTimer?.cancel();
    _adRotationTimer?.cancel();
    _bannerPageController.dispose();
    _subBannerPageController.dispose();
    super.dispose();
  }

  void _startAdRotation() {
    _adRotationTimer?.cancel();
    _adRotationTimer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (!mounted || !_isAdVisible) return;
      final ads = _visibleAds;
      if (ads.length <= 1) return;
      setState(() {
        _currentAdIndex = (_currentAdIndex + 1) % ads.length;
      });
    });
  }

  void _stopAdRotation() {
    _adRotationTimer?.cancel();
  }

  // ── Handle full screen refresh ──────────────────────────────────────────
  Future<void> _handleRefresh() async {
    try {
      _stopAdRotation();
      if (mounted) {
        setState(() {
          _currentAdIndex = 0;
          _isAdVisible = true;
          _dismissedAdIds.clear();
        });
      }
      // Run all fetches in parallel so nothing loads chunk by chunk
      await Future.wait([
        homeController.refreshAll(),
        Future(() => Get.find<PrayerTimeController>().getCurrentLocation()),
        Future(() => Get.find<PrayerTimeController>().loadPrayerTimeSettings()),
      ]);
      _startAdRotation();
    } catch (e) {
      debugPrint('_handleRefresh error: $e');
    }
  }

  void _removeCurrentAd() {
    final ads = _visibleAds;
    if (ads.isEmpty) {
      setState(() {
        _isAdVisible = false;
      });
      return;
    }

    setState(() {
      _dismissedAdIds.add(ads[_currentAdIndex.clamp(0, ads.length - 1)].id);
      final remaining = _visibleAds;
      if (remaining.isEmpty) {
        _isAdVisible = false;
        _currentAdIndex = 0;
      } else {
        _currentAdIndex = _currentAdIndex % remaining.length;
      }
    });
  }

  Future<void> _loadData() async {
    // ✅ Date formatting initialization yahan sahi jagah hai
    await initializeDateFormatting('hi', null);
    await initializeDateFormatting('ur', null);
    await initializeDateFormatting('ar', null);

    editProfileController.getProfile();
    Get.find<PrayerTimeController>().getCurrentLocation();
    Get.find<PrayerTimeController>().loadPrayerTimeSettings();
    Get.put(SettingsController(quranSettingRepo: Get.find()));
    Get.find<SettingsController>().fetchMosqueSettingsData();
    SalatWaqtService.initializeSalatWaqt();
    if (!Get.isRegistered<NotificationController>()) {
      Get.put(NotificationController());
    } else {
      Get.find<NotificationController>().fetchNotifications();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingsController>(
      builder: (_) => GetBuilder<PrayerTimeController>(
        builder: (pCtrl) => Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Stack(
            children: [
              Column(
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 11),
                  Expanded(
                    child: Obx(() {
                      if (homeController.isLoadingAll.value) {
                        return _buildHomeShimmer();
                      }
                      return RefreshIndicator(
                        onRefresh: _handleRefresh,
                        color: _kGreen,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.only(
                              bottom: (_isAdVisible && _visibleAds.isNotEmpty)
                                  ? 120
                                  : 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildDynamicMainBanner(),
                              Builder(builder: (_) {
                                final data = pCtrl.prayerTimeModel?.data;
                                final favourite =
                                    data?.favouriteMasjidTimings ?? [];
                                final membership =
                                    data?.membershipMasjidTimings ?? [];
                                final hasMembership = favourite.isNotEmpty ||
                                    membership.isNotEmpty;

                                return hasMembership
                                    ? const SizedBox.shrink()
                                    : Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            16, 0, 16, 4),
                                        child: RichText(
                                          text: TextSpan(
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.grey.shade600,
                                            ),
                                            children: [
                                              TextSpan(
                                                text:
                                                    "Please become any Masjid member"
                                                        .tr,
                                              ),
                                              const TextSpan(text: "  "),
                                              WidgetSpan(
                                                child: GestureDetector(
                                                  onTap: () => Get.toNamed(
                                                      RouteHelper
                                                          .getNearByMosqueRoute()),
                                                  child: Text(
                                                    "Click for member".tr,
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: _kGreen,
                                                      decoration: TextDecoration
                                                          .underline,
                                                      decorationColor: _kGreen,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                              }),
                              _buildPrayerCard(context, pCtrl),
                              _buildAnnouncementCard(context),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 4),
                                child: _buildGridMenu(context),
                              ),
                              _buildDuaCard(context),
                              _buildSubbannerCard(context),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: MediaQuery.of(context).padding.bottom + 4,
                child: Obx(() => _buildBottomAdBanner()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Full-screen shimmer skeleton shown while home data loads ─────────────
  Widget _buildHomeShimmer() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner placeholder
          _shimmerBox(
              height: 180, margin: const EdgeInsets.fromLTRB(16, 0, 16, 20)),
          // Prayer card placeholder
          _shimmerBox(
              height: 220, margin: const EdgeInsets.fromLTRB(16, 0, 16, 16)),
          // Announcement placeholder
          _shimmerBox(
              height: 160, margin: const EdgeInsets.fromLTRB(16, 8, 16, 16)),
          // Grid menu placeholder
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: List.generate(
                4,
                (_) => Expanded(
                  child: _shimmerBox(
                      height: 88,
                      margin: const EdgeInsets.symmetric(horizontal: 4)),
                ),
              ),
            ),
          ),
          // Dua card placeholder
          _shimmerBox(
              height: 140, margin: const EdgeInsets.fromLTRB(16, 18, 16, 0)),
          // Sub-banner placeholder
          _shimmerBox(
              height: 140, margin: const EdgeInsets.fromLTRB(16, 16, 16, 16)),
        ],
      ),
    );
  }

  Widget _shimmerBox({required double height, EdgeInsets? margin}) {
    return Container(
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
      ),
      child: _ShimmerWidget(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // HEADER  — logo + language icon + notification bell
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        bottom: 10,
        left: 16,
        right: 16,
      ),
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/icon/appbarbackground.png'),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.3),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Logo
          Image.asset(
            'assets/icon/deendari_logo.png',
            height: 38,
            fit: BoxFit.contain,
          ),
          const Spacer(),
          // Language icon
          GestureDetector(
            onTap: () => Get.toNamed(RouteHelper.LanguagePageRoute()),
            child: Container(
              padding: const EdgeInsets.all(6),
              child: const Icon(
                Icons.translate_rounded,
                color: Colors.black,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Notification bell
          GestureDetector(
            onTap: () => Get.toNamed(RouteHelper.getNotificationRoute()),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none_rounded,
                    color: Colors.black, size: 28),
                if (Get.isRegistered<NotificationController>())
                  Obx(() {
                    final count =
                        Get.find<NotificationController>().unreadCount.value;
                    if (count == 0) return const SizedBox.shrink();
                    return Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        constraints:
                            const BoxConstraints(minWidth: 16, minHeight: 16),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Refresh button
          GestureDetector(
            onTap: _handleRefresh,
            child: Container(
              padding: const EdgeInsets.all(6),
              child: const Icon(
                Icons.refresh_rounded,
                color: Colors.black,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // DYNAMIC MAIN BANNER with PageView + dots
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildDynamicMainBanner() {
    return Obx(() {
      final banners = homeController.visibleMainBanners;

      // Only keep banners that have a non-empty image URL
      final validBanners =
          banners.where((b) => b.image.toString().trim().isNotEmpty).toList();

      // Empty State: if no valid dynamic banners, hide this section (don't show static asset)
      if (validBanners.isEmpty) {
        return const SizedBox.shrink();
      }

      // Visible list shrank (schedule change): reset to the first page.
      _resetPagerIfOutOfRange(_bannerPageController, validBanners.length,
          onReset: () => _currentBannerPage = 0);

      // Main Content
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 180,
              child: PageView.builder(
                controller: _bannerPageController,
                itemCount: validBanners.length,
                onPageChanged: (i) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    setState(() => _currentBannerPage = i);
                  });
                },
                itemBuilder: (context, index) {
                  final imageUrl = validBanners[index].image.toString();
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.network(
                      imageUrl,
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 180,
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: CircularProgressIndicator(
                                color: Color(0xFF065B24)),
                          ),
                        );
                      },
                      // If the network image fails, don't fallback to the static asset — just show empty/transparent
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  );
                },
              ),
            ),
          ),

          // Dots
          if (validBanners.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  validBanners.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _currentBannerPage ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _currentBannerPage
                          ? _kGold
                          : Colors.grey.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 10),
        ],
      );
    });
  }
  Widget _buildPrayerCard(BuildContext context, PrayerTimeController ctrl) {
    final data = ctrl.prayerTimeModel?.data;
    final currentWaqt = ctrl.currentWaqtName.value.toLowerCase();

    final favourite = (ctrl.prayerTimeModel?.data?.favouriteMasjidTimings ?? [])
        .where((m) => m.showPrayerTime == 1)
        .toList();
    final membership =
        (ctrl.prayerTimeModel?.data?.membershipMasjidTimings ?? [])
            .where((m) => m.showPrayerTime == 1)
            .toList();
    final hasMasjidData = favourite.isNotEmpty ||
        membership.isNotEmpty ||
        _kUseDemoMasjidSlider;

    final prayerList = [
      {
        "key": "fajr",
        "name": "फजर",
        "time": data?.fajrStart ?? "05:11",
        "icon": Icons.nightlight_round
      },
      {
        "key": "dhuhr",
        "name": "जोहर",
        "time": data?.zuhrStart ?? "12:32",
        "icon": Icons.wb_sunny
      },
      {
        "key": "asr",
        "name": "असर",
        "time": data?.asrStart ?? "16:56",
        "icon": Icons.cloud
      },
      {
        "key": "maghrib",
        "name": "मग़रिब",
        "time": data?.maghribStart ?? "18:39",
        "icon": Icons.nightlight_round
      },
      {
        "key": "isha",
        "name": "इशा",
        "time": data?.ishaStart ?? "19:50",
        "icon": Icons.nightlight_round
      },
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // ── Full card background image ──
            Positioned.fill(
              child: Image.asset(
                'assets/icon/prayertime.png',
                fit: BoxFit.cover,
              ),
            ),

            // ── Content on top of background ──
            // IntrinsicHeight hatao, Column use karo with fixed spacing
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // TOP SECTION: dates
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Arch ke liye top space (background image ke arch ko accommodate kare)
                      const SizedBox(height: 48),

                      // Gregorian date
                      Text(
                        DateFormat('EEE, MMM dd, yyyy').format(DateTime.now()),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      // ✅ FIX: Hijri date ek line neeche, proper spacing ke saath
                      const SizedBox(height: 6),
                      Text(
                        _getFormattedDate(context),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),

                // BOTTOM: prayer times row
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                  child: hasMasjidData
                      ? _buildMasjidTimingSlider(ctrl)
                      : IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: prayerList.map((prayer) {
                              final bool isActive =
                                  currentWaqt == prayer['key'].toString();
                              return Expanded(
                                child: _buildVerticalPill(prayer, isActive),
                              );
                            }).toList(),
                          ),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getFormattedDate(BuildContext context) {
    final now = DateTime.now();
    final hijri = HijriCalendar.fromDate(now);
    final locale = Get.locale?.languageCode ?? 'en';

    // Day-of-week from Gregorian (localized)
    final weekDay = DateFormat(
            'EEE',
            locale == 'hi'
                ? 'hi'
                : locale == 'ur'
                    ? 'ur'
                    : 'en')
        .format(now);

    // Hijri month names
    const hijriMonthsEn = [
      'Muharram',
      'Safar',
      "Rabi' al-Awwal",
      "Rabi' al-Thani",
      'Jumada al-Awwal',
      'Jumada al-Thani',
      'Rajab',
      "Sha'ban",
      'Ramadan',
      'Shawwal',
      "Dhu al-Qi'dah",
      'Dhu al-Hijjah',
    ];
    const hijriMonthsAr = [
      'محرم',
      'صفر',
      'ربيع الأول',
      'ربيع الثاني',
      'جمادى الأولى',
      'جمادى الثانية',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذو القعدة',
      'ذو الحجة',
    ];
    const hijriMonthsHi = [
      'मुहर्रम',
      'सफ़र',
      'रबी अल-अव्वल',
      'रबी अल-थानी',
      'जुमादा अल-अव्वल',
      'जुमादा अल-थानी',
      'रजब',
      'शाबान',
      'रमज़ान',
      'शव्वाल',
      'ज़ुल-क़ादा',
      'ज़ुल-हिज्जा',
    ];

    final monthIndex = hijri.hMonth - 1;
    final day = hijri.hDay.toString().padLeft(2, '0');
    final year = hijri.hYear.toString();

    switch (locale) {
      case 'hi':
        return '$weekDay, $day ${hijriMonthsHi[monthIndex]} $year';
      case 'ur':
      case 'ar':
        return '$weekDay, $day ${hijriMonthsAr[monthIndex]} $year';
      default:
        return '$weekDay, $day ${hijriMonthsEn[monthIndex]} $year AH';
    }
  }

  Widget _buildVerticalPill(Map<String, dynamic> prayer, bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: isActive
            ? Colors.white.withValues(alpha: 0.95)
            : Colors.white.withValues(alpha: 0.80),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActive
              ? Theme.of(Get.context!).primaryColor.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            prayer['time'].toString(),
            style: TextStyle(
              color: _kGreen,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Icon(
            prayer['icon'] as IconData,
            color: _kGold,
            size: 20,
          ),
          const SizedBox(height: 6),
          Text(
            prayer['name'].toString(),
            style: TextStyle(
              color: _kGreen,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMasjidTimingSlider(PrayerTimeController ctrl) {
    // Only show mosques where show_prayer_time == 1
    final favourite = (ctrl.prayerTimeModel?.data?.favouriteMasjidTimings ?? [])
        .where((m) => m.showPrayerTime == 1)
        .toList();
    final membership =
        (ctrl.prayerTimeModel?.data?.membershipMasjidTimings ?? [])
            .where((m) => m.showPrayerTime == 1)
            .toList();

    // Helper: returns '--' for null/empty timing values
    String t(Map<String, String> timings, List<String> keys) {
      for (final k in keys) {
        final v = timings[k];
        if (v != null && v.trim().isNotEmpty) return v;
      }
      return '--';
    }

    final itemCards = <_MasjidCardData>[];

    // Add favourite first
    for (final mosque in favourite) {
      itemCards.add(_MasjidCardData(
        title: mosque.displayName.isNotEmpty ? mosque.displayName : mosque.name,
        subtitle: mosque.city,
        address: mosque.address,
        fajr: t(mosque.prayerTimings, ['Fajr_jamaat', 'Fajr_azaan']),
        dhuhr: t(mosque.prayerTimings, ['Dhuhr_jamaat', 'Dhuhr_azaan']),
        asr: t(mosque.prayerTimings, ['Asr_jamaat', 'Asr_azaan']),
        maghrib: t(mosque.prayerTimings, ['Maghrib_jamaat', 'Maghrib_azaan']),
        isha: t(mosque.prayerTimings, ['Isha_jamaat', 'Isha_azaan']),
        isFavourite: mosque.isFavourite,
      ));
    }
    // Then membership
    for (final mosque in membership) {
      itemCards.add(_MasjidCardData(
        title: mosque.displayName.isNotEmpty ? mosque.displayName : mosque.name,
        subtitle: mosque.city,
        address: mosque.address,
        fajr: t(mosque.prayerTimings, ['Fajr_jamaat', 'Fajr_azaan']),
        dhuhr: t(mosque.prayerTimings, ['Dhuhr_jamaat', 'Dhuhr_azaan']),
        asr: t(mosque.prayerTimings, ['Asr_jamaat', 'Asr_azaan']),
        maghrib: t(mosque.prayerTimings, ['Maghrib_jamaat', 'Maghrib_azaan']),
        isha: t(mosque.prayerTimings, ['Isha_jamaat', 'Isha_azaan']),
        isFavourite: mosque.isFavourite,
      ));
    }

    // Fallback demo cards so multi-masjid auto-slide can be tested without API data.
    if (itemCards.isEmpty && _kUseDemoMasjidSlider) {
      return _MasjidTimingSliderWidget(cards: _demoMasjidCards());
    }

    if (itemCards.isEmpty) return const SizedBox.shrink();
    return _MasjidTimingSliderWidget(cards: itemCards);
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).textTheme.bodyLarge?.color,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // TRUST ANNOUNCEMENT CARD
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildAnnouncementCard(BuildContext context) {
    return Obx(() {
      final announcements = homeController.visibleAnnouncements;
      if (announcements.isEmpty) {
        return const SizedBox.shrink();
      }

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Column(
          children: [
            SizedBox(
              height: 160,
              child: _AutoSlideList(
                itemWidth: 250,
                spacing: 12,
                itemCount: announcements.length,
                itemBuilder: (context, index) {
                  final announcement = announcements[index];
                  final bool isImage = announcement.type == "image";

                  return Container(
                    width: 250,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border:
                          Border.all(color: _kGreen.withValues(alpha: 0.16)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: isImage
                          ? Image.network(
                              announcement.imageUrl ?? "",
                              width: double.infinity,
                              height: 160,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey.shade200,
                                child: const Center(
                                  child: Icon(Icons.image_not_supported_rounded,
                                      color: Colors.black26),
                                ),
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (announcement.categoryName.isNotEmpty)
                                    Text(
                                      announcement.categoryName,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF065B24),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    announcement.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    announcement.description,
                                    maxLines: 4,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context).hintColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    });
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // GRID MENU  – Qibla | Calendar | Nearby Trust | Payment
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildGridMenu(BuildContext context) {
    final items = [
      _MenuItem("Qibla".tr, Images.Icon_Qibla,
          isSvg: true,
          onTap: () => Get.to(() => const CompassScreen(appBackButton: true))),
      _MenuItem("Calendar".tr, Images.Icon_Calender,
          isSvg: true,
          onTap: () =>
              Get.to(() => const DynamicCalendarScreen(appBackButton: true))),
      _MenuItem("Nearby Trust".tr, Images.Icon_near_mosque,
          isSvg: true,
          onTap: () => Get.toNamed(RouteHelper.getNearByMosqueRoute())),
      // _MenuItem("Payment".tr, Images.Icon_Donation,
      //     isSvg: true,
      //     onTap: () => Get.toNamed(RouteHelper.getNearByMosqueRoute())),
      _MenuItem(
        "Payment".tr,
        Images.Icon_Donation,
        isSvg: true,
        onTap: () => _showPaymentBottomSheet(context),
      ),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: items
          .map((m) => Expanded(child: _buildMenuCell(context, m)))
          .toList(),
    );
  }

  void _showPaymentBottomSheet(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: const _PaymentBottomSheet(),
      ),
    );
  }

  Widget _buildMenuCell(BuildContext context, _MenuItem m) {
    return GestureDetector(
      onTap: m.onTap,
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: m.isSvg
                ? SvgPicture.asset(m.iconPath, color: _kGreen)
                : Image.asset(m.iconPath,
                    color: _kGreen), // colorFilter used in SVG path above
          ),
          const SizedBox(height: 6),
          Text(
            m.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDuaCard(BuildContext context) {
    return Obx(() {
      final list = homeController.visibleDuas;
      if (list.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: _DuaCardSlider(list: list),
      );
    });
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // ADMIN ANNOUNCEMENT CARD — dynamic sub banners
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildSubbannerCard(BuildContext context) {
    return Obx(() {
      final banners = homeController.visibleSubBanners
          .where((b) => b.image.toString().trim().isNotEmpty)
          .toList();
      if (banners.isEmpty) {
        return const SizedBox.shrink();
      }
      _resetPagerIfOutOfRange(_subBannerPageController, banners.length);

      // Sub banners as scrollable list
      return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 140,
                child: PageView.builder(
                  controller: _subBannerPageController,
                  itemCount: banners.length,
                  itemBuilder: (context, index) {
                    final banner = banners[index];
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            banner.image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: _kGreen.withValues(alpha: 0.2),
                              child: const Icon(Icons.campaign_rounded,
                                  color: _kGreen, size: 40),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.55),
                                ],
                              ),
                            ),
                          ),
                          // Positioned(
                          //   bottom: 12,
                          //   left: 12,
                          //   right: 12,
                          //   child: Text(
                          //     banner.title,
                          //     style: const TextStyle(
                          //       color: Colors.white,
                          //       fontWeight: FontWeight.bold,
                          //       fontSize: 14,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ));
    });
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // BOTTOM AD BANNER
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildBottomAdBanner() {
    if (!_isAdVisible) return const SizedBox.shrink();

    if (homeController.isLoadingAds.value &&
        homeController.advertisements.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const SizedBox(
          height: 70,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }

    final ads = _visibleAds;
    if (ads.isEmpty) {
      return const SizedBox.shrink();
    }

    final index = _currentAdIndex.clamp(0, ads.length - 1);
    if (index != _currentAdIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _currentAdIndex = index);
      });
    }
    final ad = ads[index];
    final imageUrl = ad.mediaUrl;

    if (imageUrl.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              imageUrl,
              width: double.infinity,
              height: 70,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 70,
                color: Colors.grey.shade200,
                child: const Center(
                  child:
                      Icon(Icons.broken_image, size: 28, color: Colors.black45),
                ),
              ),
            ),
          ),
          // ── Close button (X icon) in top-right corner ───────────────────────
          Positioned(
            top: 2,
            right: 2,
            child: GestureDetector(
              onTap: _removeCurrentAd,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shimmer animation widget ─────────────────────────────────────────────
class _ShimmerWidget extends StatefulWidget {
  final Widget child;
  const _ShimmerWidget({required this.child});

  @override
  State<_ShimmerWidget> createState() => _ShimmerWidgetState();
}

class _ShimmerWidgetState extends State<_ShimmerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    // ✅ async hatao, Future<void> bhi nahi
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
    _anim = Tween<double>(begin: -2, end: 2)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    // initializeDateFormatting yahan se hatao
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment(_anim.value - 1, 0),
          end: Alignment(_anim.value + 1, 0),
          colors: const [
            Color(0xFFE8E8E8),
            Color(0xFFF5F5F5),
            Color(0xFFE8E8E8),
          ],
        ).createShader(bounds),
        child: widget.child,
      ),
    );
  }
}

// ─── Masjid Card Data Model ────────────────────────────────────────────────
class _MasjidCardData {
  final String title;
  final String subtitle;
  final String address;
  final String fajr;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;
  final bool isFavourite;

  const _MasjidCardData({
    required this.title,
    required this.subtitle,
    required this.address,
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.isFavourite,
  });
}

// ─── Masjid Timing Slider (StatefulWidget for dots) ───────────────────────
class _MasjidTimingSliderWidget extends StatefulWidget {
  final List<_MasjidCardData> cards;
  const _MasjidTimingSliderWidget({required this.cards});

  @override
  State<_MasjidTimingSliderWidget> createState() =>
      _MasjidTimingSliderWidgetState();
}

class _MasjidTimingSliderWidgetState extends State<_MasjidTimingSliderWidget> {
  final PageController _pageCtrl = PageController(viewportFraction: 0.88);
  int _currentPage = 0;
  Timer? _autoSlideTimer;

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    // Auto slide to the next masjid card when more than one is shown.
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      final count = widget.cards.length;
      if (!mounted || count <= 1 || !_pageCtrl.hasClients) return;
      final position = _pageCtrl.position;
      // Don't fight the user while they are dragging.
      if (!position.hasContentDimensions ||
          position.isScrollingNotifier.value) {
        return;
      }
      final current = _pageCtrl.page?.round() ?? _currentPage;
      final next = (current + 1) % count;
      _pageCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void didUpdateWidget(covariant _MasjidTimingSliderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cards.length != oldWidget.cards.length) {
      _startAutoSlide();
    }
    if (widget.cards.isEmpty) return;
    if (_currentPage >= widget.cards.length) {
      _currentPage = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pageCtrl.hasClients) _pageCtrl.jumpToPage(0);
      });
    }
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print("masid slide length ${widget.cards.length}");
    return Column(
      children: [
        SizedBox(
          height: 150,
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: widget.cards.length,
            physics: const ClampingScrollPhysics(),
            onPageChanged: (i) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                setState(() => _currentPage = i);
              });
            },
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(left: 5, right: 5),
                child: _MasjidSingleCard(data: widget.cards[index]),
              );
            },
          ),
        ),
        if (widget.cards.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.cards.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _currentPage ? 16 : 5,
                height: 5,
                decoration: BoxDecoration(
                  color: i == _currentPage
                      ? _kGreen
                      : Colors.grey.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ─── Single Masjid Card ────────────────────────────────────────────────────
class _MasjidSingleCard extends StatelessWidget {
  final _MasjidCardData data;
  const _MasjidSingleCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.6),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + badge row
          Row(
            children: [
              Expanded(
                child: Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _kGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: data.isFavourite
                      ? _kGold.withValues(alpha: 0.15)
                      : _kGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: data.isFavourite
                        ? _kGold.withValues(alpha: 0.5)
                        : _kGreen.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  data.isFavourite ? '★ Favourite'.tr : 'Member'.tr,
                  style: TextStyle(
                    color: data.isFavourite ? _kGold : _kGreen,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Address row
          Row(
            children: [
              Icon(Icons.location_on,
                  color: _kGreen.withValues(alpha: 0.6), size: 11),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  data.subtitle.isNotEmpty ? data.subtitle : data.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Prayer time chips row
          Row(
            children: [
              _prayerChip('फजर', data.fajr),
              const SizedBox(width: 6),
              _prayerChip('जोहर', data.dhuhr),
              const SizedBox(width: 6),
              _prayerChip('असर', data.asr),
              const SizedBox(width: 6),
              _prayerChip('मग़रिब', data.maghrib),
              const SizedBox(width: 6),
              _prayerChip('इशा', data.isha),
            ],
          ),
        ],
      ),
    );
  }

  Widget _prayerChip(String label, String time) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            time,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _kGreen,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Simple data holder ────────────────────────────────────────────────────
class _MenuItem {
  final String label;
  final String iconPath;
  final bool isSvg;
  final VoidCallback onTap;
  const _MenuItem(this.label, this.iconPath,
      {this.isSvg = false, required this.onTap});
}

// ─── Payment Bottom Sheet ──────────────────────────────────────────────────
class _PaymentBottomSheet extends StatelessWidget {
  const _PaymentBottomSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 30,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "Payment".tr,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _PaymentOptionCard(
                  icon: Images.Icon_Donation,
                  label: "Membership".tr,
                  onTap: () {
                    Get.back();
                    // Navigate to MembershipDetailScreen with a minimal model when coming from Home
                    Get.to(() => const MyTrustsPage());
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _PaymentOptionCard(
                  icon: Images.Icon_Donation,
                  label: "Donation".tr,
                  onTap: () {
                    Get.back();
                    Get.to(() => const DonationScreen());
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ─── Payment Option Card ───────────────────────────────────────────────────
class _PaymentOptionCard extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const _PaymentOptionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2ED),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(
                  icon,
                  width: 28,
                  height: 28,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF065B24),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// DUA CARD SLIDER — separate StatefulWidget to properly manage PageController
// ═══════════════════════════════════════════════════════════════════════════
// ═══════════════════════════════════════════════════════════════════════════
// AUTO SLIDE HORIZONTAL LIST — scrolls one card every 3 seconds, loops back
// ═══════════════════════════════════════════════════════════════════════════
class _AutoSlideList extends StatefulWidget {
  final int itemCount;
  final double itemWidth;
  final double spacing;
  final IndexedWidgetBuilder itemBuilder;
  final Duration interval;

  const _AutoSlideList({
    required this.itemCount,
    required this.itemWidth,
    required this.spacing,
    required this.itemBuilder,
    this.interval = const Duration(seconds: 3),
  });

  @override
  State<_AutoSlideList> createState() => _AutoSlideListState();
}

class _AutoSlideListState extends State<_AutoSlideList> {
  final ScrollController _controller = ScrollController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.interval, (_) => _slide());
  }

  void _slide() {
    if (!mounted || widget.itemCount <= 1 || !_controller.hasClients) return;
    final position = _controller.position;
    if (!position.hasContentDimensions ||
        position.isScrollingNotifier.value) {
      return; // user is dragging / list is already moving
    }
    final max = position.maxScrollExtent;
    if (max <= 0) return; // everything fits, nothing to slide
    final step = widget.itemWidth + widget.spacing;
    final pixels = position.pixels;
    double target;
    if (pixels >= max - 1) {
      target = 0; // reached the end -> loop back to the first card
    } else {
      target = ((pixels / step).round() + 1) * step;
      if (target > max) target = max;
    }
    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: _controller,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      scrollDirection: Axis.horizontal,
      itemCount: widget.itemCount,
      separatorBuilder: (_, __) => SizedBox(width: widget.spacing),
      itemBuilder: widget.itemBuilder,
    );
  }
}

class _DuaCardSlider extends StatefulWidget {
  final List<TodayDuaModel> list;
  const _DuaCardSlider({required this.list});

  @override
  State<_DuaCardSlider> createState() => _DuaCardSliderState();
}

class _DuaCardSliderState extends State<_DuaCardSlider> {
  late final PageController _pc;
  int _currentIndex = 0;
  Timer? _autoSlideTimer;

  @override
  void initState() {
    super.initState();
    _pc = PageController();
    _pc.addListener(() {
      final p = _pc.page?.round() ?? 0;
      if (p != _currentIndex && mounted) {
        setState(() => _currentIndex = p);
      }
    });
    // Auto slide to the next dua every 3 seconds.
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      final count = widget.list.length;
      if (!mounted || count <= 1 || !_pc.hasClients) return;
      final position = _pc.position;
      // Don't fight the user while they are dragging.
      if (!position.hasContentDimensions ||
          position.isScrollingNotifier.value) {
        return;
      }
      final current = _pc.page?.round() ?? 0;
      final next = (current + 1) % count;
      _pc.animateToPage(
        next,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void didUpdateWidget(covariant _DuaCardSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Visible list changed (schedule): keep the index in range.
    if (widget.list.length < oldWidget.list.length &&
        _currentIndex >= widget.list.length) {
      _currentIndex = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pc.hasClients) _pc.jumpToPage(0);
      });
    }
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.list;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── PageView ──────────────────────────────────────────────────────
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _pc,
            itemCount: list.length,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemBuilder: (_, idx) {
              final dua = list[idx];
              final isImage = dua.type == 'image' &&
                  dua.image != null &&
                  dua.image!.isNotEmpty;

              return Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: GestureDetector(
                  // Only text-type navigates to FullDuaScreen
                  onTap: isImage
                      ? null
                      : () => Get.to(
                            () => FullDuaScreen(dua: dua),
                            transition: Transition.cupertino,
                          ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: isImage
                        // ── IMAGE type ───────────────────────────────────
                        ? Image.network(
                            dua.image!,
                            width: double.infinity,
                            height: 160,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _textCard(dua),
                            loadingBuilder: (_, child, progress) =>
                                progress == null
                                    ? child
                                    : Container(
                                        height: 160,
                                        color: _kGreen.withValues(alpha: 0.15),
                                        child: const Center(
                                          child: CircularProgressIndicator(
                                              color: _kGreen, strokeWidth: 2),
                                        ),
                                      ),
                          )
                        // ── TEXT type ────────────────────────────────────
                        : _textCard(dua),
                  ),
                ),
              );
            },
          ),
        ),

        // ── Dot indicator ─────────────────────────────────────────────────
        if (list.length > 1) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(list.length, (i) {
              final isActive = i == _currentIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isActive ? _kGreen : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ],
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _textCard(TodayDuaModel dua) {
    return Stack(
      children: [
        // ── Background image ──────────────────────────────────────────────
        Positioned.fill(
          child: Image.asset(
            'assets/icon/duabackground.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(color: _kGreen.withValues(alpha: 0.9)),
          ),
        ),
        // ── Dark gradient overlay ─────────────────────────────────────────
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.50),
                  Colors.black.withValues(alpha: 0.75),
                ],
              ),
            ),
          ),
        ),
        // ── Content ───────────────────────────────────────────────────────
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: "Dua of the Day" badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        "Dua of the Day".tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Icon(Icons.auto_awesome,
                        color: Colors.amber, size: 16),
                  ],
                ),
                const SizedBox(height: 8),
                // Arabic short name
                Text(
                  dua.arShortName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  textDirection: ui.TextDirection.rtl,
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Roboto',
                  ),
                ),
                const SizedBox(height: 4),
                // English short name (title)
                Text(
                  dua.enShortName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                // English full name (body)
                Expanded(
                  child: Text(
                    dua.enFullName,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ),
                // "Read Full Dua" button
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: _kGreen,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Read Full Dua".tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_ios,
                            color: Colors.white, size: 8),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
