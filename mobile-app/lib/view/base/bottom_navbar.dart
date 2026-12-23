import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:deenverse/view/screens/calender/calender_screen.dart';
import 'package:deenverse/view/screens/compass/compass_screen.dart';
import 'package:deenverse/view/screens/home/home_screen.dart';
import 'package:deenverse/view/screens/nearby_mosque/nearby_mosque_screen.dart';
import 'package:deenverse/view/screens/profile/profile_screen.dart';
import '../../controller/mosque_controller.dart';
import '../../controller/nearby_mosque_controller.dart';
import '../../controller/subscription_controller.dart';
import '../../data/repository/subcription_repo.dart';
import '../../util/app_data.dart';

class BottomNavbarScreen extends StatefulWidget {
  const BottomNavbarScreen({super.key});

  @override
  State<BottomNavbarScreen> createState() => _BottomNavbarScreenState();
}

class _BottomNavbarScreenState extends State<BottomNavbarScreen> {
  final SubscriptionController subscriptionController =
      Get.put(SubscriptionController(subscriptionRepo: SubscriptionRepo()));

  late List<Widget> _pages;
  int _selectedPageIndex = 0;
  int centerBadgeCount = 0;

  @override
  void initState() {
    subscriptionController.fetchSubscription();
    subscriptionController.subscribeFeature();
    _pages = [
      const HomeScreen(),
      NearbyMosque(appBackButton: false),
      const CompassScreen(appBackButton: false),
      DynamicCalendarScreen(),
      const ProfileScreen(),
    ];
    super.initState();
  }

  void _selectPage(int index) {
    setState(() {
      _selectedPageIndex = index;
    });

    if (index == 1) {
      try {
        if (Get.isRegistered<NearbyMosqueController>()) {
          Get.find<NearbyMosqueController>().getLocation();
        } else {
          Get.put(NearbyMosqueController()).getLocation();
        }

        // Also refresh server-side mosque list
        if (Get.isRegistered<MosqueController>()) {
          final server = Get.find<MosqueController>();
          double lat = globalLatitude;
          double lng = globalLongitude;
          if (Get.isRegistered<NearbyMosqueController>()) {
            final n = Get.find<NearbyMosqueController>();
            if (n.latitude != null && n.longitude != null) {
              lat = n.latitude!;
              lng = n.longitude!;
            }
          }
          server.fetchMosques(lat: lat, lng: lng);
        }
      } catch (e) {
        print('Error refreshing nearby mosques: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_selectedPageIndex != 0) {
          setState(() => _selectedPageIndex = 0);
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: IndexedStack(
          index: _selectedPageIndex,
          children: _pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedPageIndex,
          onTap: _selectPage,
          selectedItemColor: Theme.of(context).primaryColor,
          unselectedItemColor: Color(0xFF8B8B8B),
          backgroundColor: Theme.of(context).cardColor,
          selectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 12,
              color: Color(0xFF8B8B8B)),
          items: [
            _buildNavItem(0, 'home'.tr, 'assets/icon/homedeactive.png',
                'assets/icon/homeactive.png',
                size: 30),
            _buildNavItem(1, "Trust".tr, 'assets/icon/trustdeactive.png',
                'assets/icon/trustactive.png',
                size: 30),
            _buildNavItem(2, "Qibla".tr, 'assets/icon/qiblainactive.png',
                'assets/icon/qiblaactive.png',
                size: 32),
            _buildNavItem(3, "Calender".tr, 'assets/icon/calenderdeactive.png',
                'assets/icon/calenderactive.png',
                size: 30),
            _buildNavItem(4, "Profile".tr, 'assets/icon/profiledeactive.png',
                'assets/icon/profileactive.png',
                size: 30),
          ],
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(
      int index, String label, String inactiveImg, String activeImg,
      {double size = 40}) {
    // <-- size parameter
    bool isSelected = _selectedPageIndex == index;
    final primaryColor = Theme.of(context).primaryColor;
    return BottomNavigationBarItem(
      icon: Padding(
        padding: const EdgeInsets.only(bottom: 6.0, top: 4.0),
        child: SizedBox(
          height: size,
          width: size,
          child: Image.asset(
            isSelected ? activeImg : inactiveImg,
            fit: BoxFit.contain,
            color: isSelected ? primaryColor : Color(0xFF8B8B8B),
          ),
        ),
      ),
      label: label,
    );
  }
}
