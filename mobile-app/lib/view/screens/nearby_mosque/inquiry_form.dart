import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../../helper/trust_agreement_gate.dart';
import '../../../util/app_constants.dart';
import '../../../util/shard_prefrences.dart';
import '../../../widgets/ToastMessages.dart';
import '../../primartbutton/primary_button.dart';
import '../profile/MapScreen.dart';
import '../profile/profile_screen.dart';

const Color _kGreen = Color(0xFF065B24);
const String _baseUrl = 'https://deendarinfo.com/api';
const String _authToken =
    'Bearer 1016|Pkex9TCqYGYkmCJq9fDcvOrPwn0oDa7rY9M8JSv756865310';

// ── Model ──────────────────────────────────────────────────────────────────
class CategoryItem {
  final int id;
  final String name;
  CategoryItem({required this.id, required this.name});

  factory CategoryItem.fromJson(Map<String, dynamic> json) =>
      CategoryItem(id: json['id'], name: json['name']);
}

// ── Controller ─────────────────────────────────────────────────────────────
// ── Controller ─────────────────────────────────────────────────────────────
class InquiryFormController extends GetxController {
  final nameCtrl = TextEditingController();
  final trustNameCtrl = TextEditingController();
  final mobileCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final titleCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();

  // ✅ Static categories — no API
  final List<CategoryItem> categories = [
    CategoryItem(id: 1, name: 'Masjid'.tr),
    CategoryItem(id: 2, name: 'Dargah'.tr),
    CategoryItem(id: 3, name: 'Madarsa'.tr),
    CategoryItem(id: 4, name: 'Committee'.tr),
  ];

  final RxList<int> selectedCategoryIds = <int>[].obs;
  final RxBool isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  Future<void> loadUserData() async {
    try {
      final storage = GetStorage();
      final user = storage.read(SharedPre.userData);
      if (user != null) {
        mobileCtrl.text = user['phone'] ?? '';
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    trustNameCtrl.dispose();
    mobileCtrl.dispose();
    addressCtrl.dispose();
    titleCtrl.dispose();
    descriptionCtrl.dispose();
    super.onClose();
  }

  void toggleCategory(int id) {
    if (selectedCategoryIds.contains(id)) {
      selectedCategoryIds.remove(id);
    } else {
      selectedCategoryIds.add(id);
    }
  }

  bool validate() {
    if (nameCtrl.text.trim().isEmpty) {
      ToastMessage.show('Please enter your name.'.tr);
      return false;
    }
    if (trustNameCtrl.text.trim().isEmpty) {
      ToastMessage.show('Please enter Trust/Masjid name.'.tr);
      return false;
    }
    if (selectedCategoryIds.isEmpty) {
      ToastMessage.show('Please select at least one category.'.tr);
      return false;
    }
    if (mobileCtrl.text.trim().length != 10) {
      ToastMessage.show('Please enter a valid 10-digit mobile number.'.tr);
      return false;
    }
    if (addressCtrl.text.trim().isEmpty) {
      ToastMessage.show('Please select an address.'.tr);
      return false;
    }
    return true;
  }

  Future<String?> submitInquiry() async {
    isSubmitting.value = true;
    try {
      final token = await SharedPre.getStringValue(SharedPre.userToken);

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/inquiries'),
      );
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      final selectedNames = categories
          .where((c) => selectedCategoryIds.contains(c.id))
          .map((c) => c.name)
          .toList();

      request.fields['name'] = nameCtrl.text.trim();
      request.fields['trust_name'] = trustNameCtrl.text.trim();
      request.fields['mobile'] = mobileCtrl.text.trim();
      request.fields['address'] = addressCtrl.text.trim();
      request.fields['title'] = titleCtrl.text.trim();
      request.fields['description'] = descriptionCtrl.text.trim();

      for (final name in selectedNames) {
        request.fields['categories[]'] = name;
      }

      debugPrint('Inquiry fields: ${request.fields}');

      final response = await request.send();
      final body = await response.stream.bytesToString();
      final decoded = jsonDecode(body);

      if (response.statusCode == 200 && decoded['status'] == true) {
        return decoded['message'] ?? 'Inquiry submitted successfully'.tr;
      } else {
        _snack('Error'.tr,
            decoded['message'] ?? 'Submission failed. Please try again.'.tr);
        return null;
      }
    } catch (e) {
      _snack(
          'Error'.tr, 'Something went wrong. Please check your connection.'.tr);
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }

  void _snack(String title, String msg, {bool isError = true}) {
    Get.snackbar(
      title,
      msg,
      backgroundColor: isError ? Colors.red.shade50 : Colors.green.shade50,
      colorText: isError ? Colors.red.shade800 : Colors.green.shade800,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: Icon(
        isError ? Icons.error_outline : Icons.check_circle_outline,
        color: isError ? Colors.red.shade600 : Colors.green.shade600,
      ),
    );
  }
}

// ── Screen ─────────────────────────────────────────────────────────────────
class InquiryFormScreen extends StatelessWidget {
  const InquiryFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(InquiryFormController());

    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            _buildHeader(context),
            // ✅ Loading check hata do — direct form dikhao
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
                physics: const BouncingScrollPhysics(),
                child: _InquiryFormBody(ctrl: ctrl),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/icon/appbarbackground.png'),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withValues(alpha: 0.3),
              blurRadius: 6,
              offset: const Offset(0, 4)),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 56,
          child: Stack(alignment: Alignment.center, children: [
            Positioned(
              left: 4,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.black, size: 22),
                onPressed: () => Get.back(),
              ),
            ),
            Text("Inquiry Form".tr,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black)),
          ]),
        ),
      ),
    );
  }
}

// ── Form Body ───────────────────────────────────────────────────────────────
class _InquiryFormBody extends StatefulWidget {
  final InquiryFormController ctrl;
  const _InquiryFormBody({required this.ctrl});

  @override
  State<_InquiryFormBody> createState() => _InquiryFormBodyState();
}

class _InquiryFormBodyState extends State<_InquiryFormBody> {
  InquiryFormController get c => widget.ctrl;

  // ✅ Fix: setState for immediate checkbox UI update
  void _toggleCategory(int id) {
    c.toggleCategory(id);
    setState(() {});
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  Widget _label(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(t,
          style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).textTheme.bodyLarge?.color)));

  InputDecoration _dec(String hint, {Widget? suffix}) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      filled: true,
      fillColor: Theme.of(context).cardColor,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.25))),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.25))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _kGreen)),
      suffixIcon: suffix);

  Widget _gap([double h = 16]) => SizedBox(height: h);

  Widget _sectionTitle(String t) => Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
          color: _kGreen.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _kGreen.withValues(alpha: 0.2))),
      child: Text(t,
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.bold, color: _kGreen)));

  // ── Open Map ───────────────────────────────────────────────────────────────
  Future<void> _openMap() async {
    final result = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) =>
                const MapScreen(mapKey: AppConstants.MAPS_API_KEY)));
    if (result != null && result is Map) {
      final parts = <String>[];
      if ((result['address'] ?? '').toString().isNotEmpty) {
        parts.add(result['address'].toString());
      }
      if ((result['city'] ?? '').toString().isNotEmpty) {
        parts.add(result['city'].toString());
      }
      if ((result['state'] ?? '').toString().isNotEmpty) {
        parts.add(result['state'].toString());
      }
      if ((result['pincode'] ?? '').toString().isNotEmpty) {
        parts.add(result['pincode'].toString());
      }
      setState(() {
        c.addressCtrl.text = parts.join(', ');
      });
    }
  }

  // ── Summary / Confirm Dialog ───────────────────────────────────────────────
  Future<void> _showSummary() async {
    if (!c.validate()) return;

    final agreed = await showTrustAgreement();
    if (!agreed) return;

    final selectedCategoryNames = c.categories
        .where((cat) => c.selectedCategoryIds.contains(cat.id))
        .map((cat) => cat.name)
        .join(', ');

    showDialog(
        context: context,
        builder: (_) => Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                          child: Text("Confirm Your Details".tr,
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: _kGreen))),
                      const SizedBox(height: 16),
                      const Divider(),
                      _sRow("Full Name".tr, c.nameCtrl.text.trim()),
                      _sRow(
                          "Trust/Masjid Name".tr, c.trustNameCtrl.text.trim()),
                      _sRow("Category".tr, selectedCategoryNames),
                      _sRow("Mobile".tr, c.mobileCtrl.text.trim()),
                      _sRow("Address".tr, c.addressCtrl.text.trim()),
                      if (c.titleCtrl.text.trim().isNotEmpty)
                        _sRow("Title".tr, c.titleCtrl.text.trim()),
                      if (c.descriptionCtrl.text.trim().isNotEmpty)
                        _sRow("Description".tr, c.descriptionCtrl.text.trim()),
                      const Divider(height: 20),
                      const SizedBox(height: 8),
                      Text("Do you want to submit this inquiry?".tr,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 16),
                      Row(children: [
                        Expanded(
                            child: OutlinedButton(
                          onPressed: () => Get.back(),
                          style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: _kGreen),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10))),
                          child: Text("No".tr,
                              style: const TextStyle(color: _kGreen)),
                        )),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Obx(() => ElevatedButton(
                                onPressed: c.isSubmitting.value
                                    ? null
                                    : () async {
                                        final msg = await c.submitInquiry();
                                        if (msg != null) {
                                          Get.back(); // dialog band karo
                                          Get.back(); // form se bahar

                                          // ✅ Dialog band hone ke baad message dikhao
                                          ScaffoldMessenger.of(Get.context!)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(msg),
                                              backgroundColor:
                                                  Colors.green.shade700,
                                              behavior:
                                                  SnackBarBehavior.floating,
                                              margin: const EdgeInsets.all(16),
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10)),
                                              duration:
                                                  const Duration(seconds: 3),
                                            ),
                                          );

                                          // ✅ ProfileScreen pe navigate
                                          Get.to(() => const ProfileScreen());
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: _kGreen,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10))),
                                child: c.isSubmitting.value
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2))
                                    : Text("Yes".tr,
                                        style: const TextStyle(
                                            color: Colors.white)),
                              )),
                        ),
                      ]),
                    ],
                  )),
            ));
  }

  Widget _sRow(String label, String val) {
    if (val.isEmpty) return const SizedBox.shrink();
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 120,
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey))),
          Expanded(
              child: Text(val,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500))),
        ]));
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionTitle("Inquiry Information".tr),

      _label("Full Name".tr),
      TextField(
        controller: c.nameCtrl,
        // inputFormatters: [
        //   FilteringTextInputFormatter.allow(
        //     RegExp(r"[\p{L}\s]+", unicode: true),
        //   ),
        //   FilteringTextInputFormatter.deny(RegExp(r"^\s+")),
        // ],
        textCapitalization: TextCapitalization.words,
        decoration: _dec("Enter Full Name".tr),
      ),
      _gap(),

      _label("Trust / Masjid Name".tr),
      TextField(
        controller: c.trustNameCtrl,
        // inputFormatters: [
        //   FilteringTextInputFormatter.allow(
        //     RegExp(r"[\p{L}0-9\s]+", unicode: true),
        //   ),
        //   FilteringTextInputFormatter.deny(RegExp(r"^\s+")),
        // ],
        textCapitalization: TextCapitalization.words,
        decoration: _dec("Enter Trust / Masjid name".tr),
      ),
      _gap(),

      _label("Mobile Number".tr),
      TextField(
        controller: c.mobileCtrl,
        maxLength: 10,
        keyboardType: TextInputType.phone,
        readOnly: true,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: _dec("+91 XXXXXXXXXX".tr),
      ),
      _gap(4),

      // ── Category (Dynamic + Checkbox) ──────────────────────────────────
      _label("Category".tr),
      Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.25)),
        ),
        child: c.categories.isEmpty
            ? Container(
                padding: const EdgeInsets.all(14),
                child: const Center(
                  child: Text("No categories found",
                      style: TextStyle(color: Colors.grey, fontSize: 13)),
                ),
              )
            : ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: c.categories.length,
                separatorBuilder: (_, __) => Divider(
                  height: 1,
                  color: Colors.grey.withValues(alpha: 0.15),
                ),
                itemBuilder: (_, i) {
                  final cat = c.categories[i];
                  // ✅ isSelected now reads from local state via setState
                  final isSelected = c.selectedCategoryIds.contains(cat.id);
                  return InkWell(
                    onTap: () => _toggleCategory(cat.id),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 2),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              cat.name,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: isSelected ? _kGreen : null,
                              ),
                            ),
                          ),
                          Checkbox(
                            value: isSelected,
                            onChanged: (_) => _toggleCategory(cat.id),
                            activeColor: _kGreen,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4)),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      _gap(),

      _label("Address".tr),
      GestureDetector(
        onTap: _openMap,
        child: AbsorbPointer(
          child: TextField(
            controller: c.addressCtrl,
            maxLines: 2,
            decoration: _dec(
              "Address".tr,
              suffix: const Padding(
                padding: EdgeInsets.only(right: 10, top: 10),
                child: Icon(Icons.map_outlined, color: _kGreen, size: 22),
              ),
            ),
          ),
        ),
      ),
      _gap(20),

      _sectionTitle("Additional Details (Optional)".tr),

      _label("Title (Optional)".tr),
      TextField(
        controller: c.titleCtrl,
        decoration: _dec("Enter inquiry title".tr),
      ),
      _gap(),

      _label("Description (Optional)".tr),
      TextField(
        controller: c.descriptionCtrl,
        maxLines: 4,
        decoration: _dec("Enter description".tr),
      ),
      _gap(24),

      PrimaryBtn(title: "Submit Inquiry".tr, onPressed: _showSummary),
      _gap(20),
    ]);
  }
}
