import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../../controller/nearby_mosque_controller.dart';
import '../../../helper/auth_interceptor.dart';
import '../../../util/app_constants.dart';
import '../../../util/shard_prefrences.dart';
import 'nearby_mosque_screen.dart';

class DonationScreen extends StatefulWidget {
  const DonationScreen({Key? key}) : super(key: key);

  @override
  State<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends State<DonationScreen> {
  bool isLoading = true;
  List<dynamic> trustTimeList = [];

  @override
  void initState() {
    super.initState();
    fetchDonationCategories();
  }

  Future<void> fetchDonationCategories() async {
    setState(() => isLoading = true);

    final token = await SharedPre.getStringValue(SharedPre.userToken);
    if (token.isEmpty) {
      debugPrint('Missing user token for donation dropdown');
      setState(() => isLoading = false);
      return;
    }

    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };

    final dio = DioFactory.create();
    try {
      final response = await dio.get(
        '${AppConstants.BASE_URL}/api/dropdowns',
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final trustTimes = data['data']?['trust_time'];

        setState(() {
          if (trustTimes is List) {
            trustTimeList = trustTimes;
          } else {
            trustTimeList = [];
          }
          isLoading = false;
        });
      } else {
        debugPrint(
            'Dropdowns API failed: ${response.statusCode} ${response.statusMessage}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint('Error fetching dropdowns: $e');
      setState(() => isLoading = false);
    }
  }

  // Helper method to map API names to specific UI data (Icons and Subtitles)
  Map<String, dynamic> _getUICustomizationForName(String name) {
    switch (name.toLowerCase()) {
      case 'madarsa':
        return {
          'icon': Icons.menu_book_rounded,
          'subtitle': 'Support religious education'
        };
      case 'masjid':
        return {
          'icon': Icons.mosque_rounded, // Requires Flutter 3.0+
          'subtitle': 'Maintenance & construction'
        };
      case 'dargah':
        return {
          'icon': Icons.account_balance_rounded,
          'subtitle': 'Preservation & services'
        };
      case 'imdad committee':
        return {
          'icon': Icons.groups_rounded,
          'subtitle': 'Welfare and social aid'
        };
      default: // For "Others" or unmapped categories
        return {
          'icon': Icons.interests_rounded,
          'subtitle': 'General charitable acts'
        };
    }
  }

  // Your Header code modified to show "Donation"
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        image: const DecorationImage(
          image: AssetImage(
              'assets/icon/appbarbackground.png'), // Ensure this asset exists
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2)),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 60,
          child: Stack(alignment: Alignment.center, children: [
            Positioned(
              left: 8,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.black, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Text(
              "Donation".tr, // Changed from "Family Member"
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.green))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    itemCount: trustTimeList.length,
                    itemBuilder: (context, index) {
                      var item = trustTimeList[index];
                      var uiData = _getUICustomizationForName(item['name']);
                      final trustTypeId = item['id'] is int
                          ? item['id'] as int
                          : int.tryParse(item['id']?.toString() ?? '0') ?? 0;

                      return GestureDetector(
                        onTap: () {
                          if (trustTypeId <= 0) return;

                          // Get already-fetched location from NearbyMosqueController
                          double? lat;
                          double? lng;
                          if (Get.isRegistered<NearbyMosqueController>()) {
                            final ctrl = Get.find<NearbyMosqueController>();
                            lat = ctrl.latitude ?? ctrl.position?.latitude;
                            lng = ctrl.longitude ?? ctrl.position?.longitude;
                          }

                          // Navigate immediately — NearbyMosque will use
                          // passed lat/lng or its own controller location
                          Get.to(() => NearbyMosque(
                                appBackButton: true,
                                trustId: trustTypeId,
                                latitude: lat,
                                longitude: lng,
                                type: "donation",
                              ));
                        },
                        child: _buildDonationCard(
                          title: item['name'],
                          subtitle: uiData['subtitle'],
                          icon: uiData['icon'],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // UI Widget for the Card from the screenshot
  Widget _buildDonationCard({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Green Icon Box
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F3EF), // Light green background
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF1E824C), // Dark green icon
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          // Text Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          // Forward Arrow
          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: Colors.black26,
            size: 16,
          ),
        ],
      ),
    );
  }
}
