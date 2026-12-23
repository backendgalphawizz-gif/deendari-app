import 'dart:convert';

import 'package:deenverse/util/app_constants.dart';
import 'package:deenverse/util/images.dart';
import 'package:deenverse/view/screens/Auth/select_lang.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../controller/edit_profile_controller.dart';
import '../../../helper/auth_service.dart';
import '../../../controller/localization_controller.dart';
import '../../../helper/route_helper.dart';
import '../../../theme/app_color.dart';
import '../../../util/shard_prefrences.dart';
import '../../../widgets/ToastMessages.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final EditProfileController editProfileController =
      Get.put(EditProfileController());

  @override
  void initState() {
    super.initState();
    editProfileController.getProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFDFF),
      body: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 15),
          _buildProfileInfo(),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildMainActions(),
                  const SizedBox(height: 20),
                  _buildSecondaryActions(), // Isme FAQ add kar diya hai
                  const SizedBox(height: 25),
                  _buildLogoutButton(),
                  const SizedBox(height: 12),
                  _buildDeleteAccountButton(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      // Using Column to ensure size is calculated including the overflow
      children: [
        SizedBox(
          height: 230,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 220,
                child: Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/icon/appbarbackground.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 15),
                      child: Text(
                        'Profile'.tr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0, // Align precisely at bottom of the 270px container
                child: _buildFixedProfileAvatar(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFixedProfileAvatar() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))
            ],
          ),
          child: Obx(() {
            final imageUrl = AppConstants.profileImageUrl(
                editProfileController.profileImageUrl.value);
            return CircleAvatar(
              radius: 55,
              backgroundColor: Colors.grey[200],
              backgroundImage: imageUrl.isNotEmpty
                  ? NetworkImage(imageUrl)
                  : const AssetImage(Images.DEFAULTPROILFEIMAGE),
              onBackgroundImageError: imageUrl.isNotEmpty
                  ? (_, __) {}
                  : null,
            );
          }),
        ),
        GestureDetector(
          onTap: () => Get.toNamed(RouteHelper.editProfile),
          behavior: HitTestBehavior.opaque, // Ensure tap is detected
          child: Container(
            margin: const EdgeInsets.only(right: 2, bottom: 2),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0D4634),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(Icons.edit, size: 16, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileInfo() {
    return Column(
      children: [
        Obx(() => Text(
              editProfileController.fullName.value.isEmpty
                  ? 'user_name_placeholder'.tr
                  : editProfileController.fullName.value,
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            )),
      ],
    );
  }

  Widget _buildMainActions() {
    return _buildMenuContainer([
      _buildMenuItem(
        icon: Icons.person_outline,
        title: 'Personal Information'.tr,
        subtitle: 'Manage your name and security'.tr,
        // iconColor: const Color(0xFF10B981),
        bgColor: const Color(0xFFF3F4F6),
        onTap: () => Get.toNamed(RouteHelper.editProfile),
      ),
      _buildDivider(),
      _buildMenuItem(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Payment History'.tr,
        subtitle: 'View all your past transactions'.tr,
        // iconColor: const Color(0xFF3B82F6),
        bgColor: const Color(0xFFF3F4F6),
        onTap: () => Get.toNamed(RouteHelper.PaymentHistory),
      ),
      _buildDivider(),

      _buildMenuItem(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Inquiry Form'.tr,
        subtitle: 'View all your Inquiry'.tr,
        // iconColor: const Color(0xFF3B82F6),
        bgColor: const Color(0xFFF3F4F6),
        onTap: () => Get.toNamed(RouteHelper.inquiryForm),
      ),
      _buildDivider(),
      _buildMenuItem(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Inquiry Request List'.tr,
        subtitle: 'View all your Inquiry list'.tr,
        // iconColor: const Color(0xFF3B82F6),
        bgColor: const Color(0xFFF3F4F6),
        onTap: () => Get.toNamed(RouteHelper.InquiryHistory),
      ),
      _buildDivider(),
      // _buildMenuItem(
      //   icon: Icons.receipt_long_outlined,
      //   title: 'Donation History'.tr,
      //   subtitle: 'Download your donation receipts'.tr,
      //   iconColor: const Color(0xFFF59E0B),
      //   bgColor: const Color(0xFFFFF7ED),
      //   onTap: () => Get.toNamed(RouteHelper.donationHistory),
      // ),
      // _buildDivider(),
      GetBuilder<LocalizationController>(builder: (localizationController) {
        return _buildMenuItem(
          icon: Icons.language,
          title: 'Language Settings'.tr,
          subtitle: localizationController.languages.isNotEmpty &&
                  localizationController.selectedIndex <
                      localizationController.languages.length
              ? localizationController
                      .languages[localizationController.selectedIndex]
                      .languageName ??
                  'english'.tr
              : 'english'.tr,
          // iconColor: const Color(0xFF8B5CF6),
          bgColor: const Color(0xFFF3F4F6),
          isLanguage: true,
          onTap: () => Get.to(() => LanguageSelectionScreen1()),
        );
      }),
    ]);
  }

  Widget _buildSecondaryActions() {
    return _buildMenuContainer([
      _buildMenuItem(
        icon: Icons.shield_outlined,
        title: 'Privacy Policy'.tr,
        subtitle: 'How we protect your data'.tr,
        // iconColor: const Color(0xFF6B7280),
        bgColor: const Color(0xFFF3F4F6),
        onTap: () => Get.toNamed(RouteHelper.privacyPolicy),
      ),
      _buildDivider(),
      _buildMenuItem(
        icon: Icons.description_outlined,
        title: 'Terms & Conditions'.tr,
        subtitle: 'Our rules and guidelines'.tr,
        // iconColor: const Color(0xFF6B7280),
        bgColor: const Color(0xFFF3F4F6),
        onTap: () => Get.toNamed(RouteHelper.termsConditions),
      ),
      _buildDivider(),
      // --- FAQ Section ---
      _buildMenuItem(
        icon: Icons.help_outline,
        title: 'FAQ'.tr,
        subtitle: 'Frequently asked questions'.tr,
        // iconColor: const Color(0xFF6B7280),
        bgColor: const Color(0xFFF3F4F6),
        onTap: () => Get.toNamed(RouteHelper.faq),
      ),
    ]);
  }

  Widget _buildMenuContainer(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    // required Color iconColor,
    required Color bgColor,
    required VoidCallback onTap,
    bool isLanguage = false,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: bgColor, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: Colors.grey[500], size: 22),
      ),
      title: Text(title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: TextStyle(fontSize: 12, color: Colors.grey[500])),
      trailing: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // if (isLanguage)
          //   const Icon(Icons.translate, size: 18, color: Colors.grey),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildDivider() => const Divider(
      height: 1, thickness: 1, indent: 60, color: Color(0xFFF3F4F6));

  Widget _buildLogoutButton() {
    return InkWell(
      onTap: () async {
        // Show confirmation dialog before logging out
        final bool? confirm = await Get.dialog<bool>(
          AlertDialog(
            backgroundColor: Theme.of(context).canvasColor,
            title: Center(
              child: Text(
                'Logout'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: Theme.of(context).textTheme.titleLarge?.color ??
                      Colors.black,
                ),
              ),
            ),
            content: Text(
              'Are you sure you want to logout?'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color),
            ),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.grey2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => Get.back(result: false),
                child: Text('no'.tr),
              ),
              // TextButton(
              //   onPressed: () => Get.back(result: false),
              //   child: Text('no'.tr,
              //       style: TextStyle(color: Theme.of(context).hintColor)),
              // ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1A6B3C),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => Get.back(result: true),
                child: Text('yes'.tr),
              ),
            ],
          ),
          barrierDismissible: false,
        );

        if (confirm == true) {
          await logoutUser();
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout, color: Color(0xFFEF4444), size: 20),
            const SizedBox(width: 8),
            Text('Logout'.tr,
                style: const TextStyle(
                    color: Color(0xFFEF4444),
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Future<void> logoutUser() async {
    await SharedPre.clearAll();
    ToastMessage.show('You have been logged out successfully'.tr);
    Get.offAllNamed(RouteHelper.EnterMobile());
  }

  Widget _buildDeleteAccountButton() {
    return InkWell(
      onTap: () async {
        final bool? confirm = await Get.dialog<bool>(
          AlertDialog(
            backgroundColor: Theme.of(context).canvasColor,
            title: Center(
              child: Text(
                'Delete Account'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: Theme.of(context).textTheme.titleLarge?.color ??
                      Colors.black,
                ),
              ),
            ),
            content: Text(
              'Are you sure you want to delete your account?'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color),
            ),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.grey2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => Get.back(result: false),
                child: Text('no'.tr),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => Get.back(result: true),
                child: Text('yes'.tr),
              ),
            ],
          ),
          barrierDismissible: false,
        );

        if (confirm == true) {
          await deleteUserAccount();
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
            color: const Color(0xFFFEE2E2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFECACA))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.delete_forever_outlined,
                color: Color(0xFFB91C1C), size: 20),
            const SizedBox(width: 8),
            Text('Delete Account'.tr,
                style: const TextStyle(
                    color: Color(0xFFB91C1C),
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Future<String> _resolveUserPhone() async {
    String phone = await SharedPre.getStringValue('userPhone');
    if (phone.isEmpty) {
      final userData = SharedPre.getValue(SharedPre.userData);
      if (userData is Map) {
        phone = (userData['phone'] ?? userData['mobile'] ?? '').toString();
      }
    }
    if (phone.isEmpty) {
      phone = editProfileController.mobileNumberController.text.trim();
    }
    return phone;
  }

  Future<void> deleteUserAccount() async {
    final phone = await _resolveUserPhone();
    if (phone.isEmpty) {
      ToastMessage.show('Phone number not found'.tr);
      return;
    }

    try {
      final token = await SharedPre.getStringValue(SharedPre.userToken);
      final response = await http
          .post(
            Uri.parse(
                '${AppConstants.BASE_URL}${AppConstants.DELETE_USER_BY_PHONE}'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              if (token.isNotEmpty) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'phone': phone}),
          )
          .timeout(const Duration(seconds: 60));

      if (AuthService.checkHttpResponse(response)) return;

      Map<String, dynamic>? decoded;
      try {
        final body = jsonDecode(response.body);
        if (body is Map<String, dynamic>) {
          decoded = body;
        } else if (body is Map) {
          decoded = Map<String, dynamic>.from(body);
        }
      } catch (_) {}

      final status = decoded?['status'];
      final message =
          decoded?['message']?.toString() ?? 'Something went wrong'.tr;
      final lowerMessage = message.toLowerCase();

      final deleted = status == true ||
          status == 1 ||
          lowerMessage.contains('deleted') ||
          (lowerMessage.contains('success') && !lowerMessage.contains('not'));

      if (deleted) {
        await SharedPre.clearAll();
        ToastMessage.show(
            decoded?['message']?.toString() ?? 'Account deleted successfully'.tr);
        Get.offAllNamed(RouteHelper.EnterMobile());
      } else {
        ToastMessage.show(message);
      }
    } catch (e) {
      ToastMessage.show('Failed to delete account'.tr);
    }
  }
}
