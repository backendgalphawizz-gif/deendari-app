import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';

import '../../../helper/auth_interceptor.dart';
import '../../../util/shard_prefrences.dart';

// ─── Theme Colors ─────────────────────────────────────────────────────────────
// Primary green : Color(0xFF0D4634)
// Accent orange : Color(0xFFF97316)
// Background    : Color(0xFFF5F6FA)

// ─── Controller ──────────────────────────────────────────────────────────────

class termspolicyController extends GetxController {
  var isLoading = true.obs;
  var privacyPolicy = ''.obs;
  var termsConditions = ''.obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSettings();
  }

  Future<void> fetchSettings() async {
    try {
      isLoading(true);
      errorMessage('');
      String token = await SharedPre.getStringValue(SharedPre.userToken);
      if (token.isEmpty) {
        // Use an existing translation key so UI shows localized message
        throw Exception('Login or Signup to Your Account');
      }

      var headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      var dio = DioFactory.create();
      var response = await dio.request(
        'https://deendarinfo.com/api/settings',
        options: Options(method: 'GET', headers: headers),
        queryParameters: {'mosque_id': '15'},
      );

      if (response.statusCode == 200) {
        final data = response.data['data'];
        privacyPolicy(data['privacy_policy'] ?? '');
        termsConditions(data['terms_and_conditions'] ?? '');
      } else {
        errorMessage(response.statusMessage ?? 'Something went wrong');
      }
    } on DioException catch (e) {
      errorMessage(e.message ?? 'Network error');
    } catch (e) {
      errorMessage('Unexpected error: $e');
    } finally {
      isLoading(false);
    }
  }
}

// ─── Privacy Policy Screen ────────────────────────────────────────────────────

class PrivacyPolicyScreen extends StatelessWidget {
  PrivacyPolicyScreen({super.key});

  final termspolicyController controller = Get.put(termspolicyController());

  @override
  Widget build(BuildContext context) {
    return _HtmlContentScreen(
      title: 'Privacy Policy'.tr,
      icon: Icons.shield_outlined,
      contentObs: controller.privacyPolicy,
      isLoadingObs: controller.isLoading,
      errorObs: controller.errorMessage,
      onRetry: controller.fetchSettings,
    );
  }
}

// ─── Terms & Conditions Screen ────────────────────────────────────────────────

class TermsConditionsScreen extends StatelessWidget {
  TermsConditionsScreen({super.key});

  final termspolicyController controller = Get.put(termspolicyController());

  @override
  Widget build(BuildContext context) {
    return _HtmlContentScreen(
      title: 'Terms & Conditions'.tr,
      icon: Icons.description_outlined,
      contentObs: controller.termsConditions,
      isLoadingObs: controller.isLoading,
      errorObs: controller.errorMessage,
      onRetry: controller.fetchSettings,
    );
  }
}

// ─── Shared HTML Content Screen ───────────────────────────────────────────────

class _HtmlContentScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final RxString contentObs;
  final RxBool isLoadingObs;
  final RxString errorObs;
  final VoidCallback onRetry;

  static const Color primaryColor = Color(0xFF0D4634);
  static const Color accentColor = Color(0xFFF97316);
  static const Color bgColor = Color(0xFFF5F6FA);

  const _HtmlContentScreen({
    required this.title,
    required this.icon,
    required this.contentObs,
    required this.isLoadingObs,
    required this.errorObs,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // ── Custom AppBar ──────────────────────────────────────────────
          _buildHeader(),

          // ── Content ───────────────────────────────────────────────────
          Expanded(
            child: Obx(() {
              if (isLoadingObs.value) {
                return const Center(
                  child: CircularProgressIndicator(color: primaryColor),
                );
              }
              if (errorObs.value.isNotEmpty) {
                return _buildErrorState();
              }
              if (contentObs.value.isEmpty) {
                return _buildEmptyState();
              }
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
                child: Html(
                  data: contentObs.value,
                  style: {
                    "body": Style(
                      fontSize: FontSize(14.5),
                      color: const Color(0xFF374151),
                      lineHeight: LineHeight(1.75),
                      margin: Margins.zero,
                      padding: HtmlPaddings.zero,
                    ),
                    "h1": Style(
                      fontSize: FontSize(20),
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                      margin: Margins.only(bottom: 8),
                    ),
                    "h2": Style(
                      fontSize: FontSize(17),
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                      margin: Margins.only(bottom: 6, top: 12),
                    ),
                    "h3": Style(
                      fontSize: FontSize(15),
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                    ),
                    "strong": Style(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F2937),
                    ),
                    "p": Style(
                      margin: Margins.only(bottom: 10),
                      fontSize: FontSize(14.5),
                      color: const Color(0xFF4B5563),
                      lineHeight: LineHeight(1.75),
                    ),
                    "a": Style(
                      color: accentColor,
                      textDecoration: TextDecoration.underline,
                    ),
                    "li": Style(
                      fontSize: FontSize(14.5),
                      color: const Color(0xFF4B5563),
                      lineHeight: LineHeight(1.75),
                    ),
                    "ul": Style(margin: Margins.only(bottom: 10)),
                    "ol": Style(margin: Margins.only(bottom: 10)),
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Custom AppBar ─────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      height: 120,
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
      child: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            Positioned(
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                onPressed: () => Get.back(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Error State ───────────────────────────────────────────────────────────
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.wifi_off_rounded,
                  size: 48, color: Colors.red.shade300),
            ),
            const SizedBox(height: 20),
            Text(
              errorObs.value,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Empty State ───────────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: primaryColor),
          ),
          const SizedBox(height: 16),
          Text(
            'No content available'.tr,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
