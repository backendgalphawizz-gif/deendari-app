// ignore_for_file: deprecated_member_use
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';

import '../../../controller/request_to_join_controller.dart';
import '../../../util/app_constants.dart';
import '../../primartbutton/primary_button.dart';
import '../profile/MapScreen.dart';
import 'nearby_mosque_screen.dart';

const Color _kGreen = Color(0xFF065B24);

class RequestToJoinScreen extends StatelessWidget {
  final int mosqueId;
  const RequestToJoinScreen({super.key, required this.mosqueId});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(RequestToJoinController());
    ctrl.mosqueId = mosqueId;

    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: Obx(() => ctrl.isLoadingDropdowns.value
                  ? const Center(
                      child: CircularProgressIndicator(color: _kGreen))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
                      physics: const BouncingScrollPhysics(),
                      child: _FormBody(ctrl: ctrl),
                    )),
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
            Text("Request To Join".tr,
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

// ── Form body ────────────────────────────────────────────────────────────────
class _FormBody extends StatefulWidget {
  final RequestToJoinController ctrl;
  const _FormBody({required this.ctrl});
  @override
  State<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends State<_FormBody> {
  RequestToJoinController get c => widget.ctrl;

  final List<Map<String, String>> _genderOptions = [
    {'value': 'Male', 'label': 'male'.tr},
    {'value': 'Female', 'label': 'female'.tr},
    {'value': 'Other', 'label': 'other'.tr},
  ];
  final List<Map<String, String>> _ownershipOptions = [
    {'value': 'Rented', 'label': 'rented'.tr},
    {'value': 'Owned', 'label': 'owned'.tr},
  ];
  final List<Map<String, String>> _feeType = [
    {'value': 'Monthly', 'label': 'monthly'.tr},
    {'value': 'Yearly', 'label': 'yearly'.tr},
  ];
  final List<Map<String, String>> _docOptions = [
    {'value': 'Pan Card', 'label': 'Pan Card'.tr},
    {'value': 'Aadhar Card', 'label': 'Aadhar Card'.tr},
    {'value': 'Voting Card', 'label': 'Voting Card'.tr},
  ];

  // ── helpers ────────────────────────────────────────────────────────────────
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

  // ── Searchable API dropdown ────────────────────────────────────────────────
  Widget _apiDropSearchable(
      {required String label,
      required String hint,
      required List<DropdownItem> items,
      required int selectedId,
      required void Function(DropdownItem) onChanged}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _label(label),
      GestureDetector(
        onTap: () => _showSearchableDropdown(items, selectedId, onChanged),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.25))),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  selectedId == 0
                      ? hint
                      : items
                          .firstWhere((e) => e.id == selectedId,
                              orElse: () => DropdownItem(id: 0, name: hint))
                          .name,
                  style: TextStyle(
                    fontSize: 13,
                    color: selectedId == 0 ? Colors.grey : Colors.black,
                  ),
                ),
              ),
              const Icon(Icons.arrow_drop_down, color: _kGreen),
            ],
          ),
        ),
      ),
    ]);
  }

  void _showSearchableDropdown(List<DropdownItem> items, int selectedId,
      void Function(DropdownItem) onChanged) {
    List<DropdownItem> filtered = items;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search'.tr,
                    prefixIcon: const Icon(Icons.search, color: _kGreen),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: _kGreen, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                  onChanged: (v) {
                    setState(() {
                      filtered = items
                          .where((e) =>
                              e.name.toLowerCase().contains(v.toLowerCase()))
                          .toList();
                    });
                  },
                ),
              ),
              Flexible(
                child: filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                            child: Text('No results found'.tr,
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 13))),
                      )
                    : ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.5,
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final item = filtered[i];
                            return ListTile(
                              visualDensity: VisualDensity.compact,
                              title: Text(item.name,
                                  style: const TextStyle(fontSize: 13)),
                              onTap: () {
                                onChanged(item);
                                Navigator.pop(ctx);
                              },
                              selected: item.id == selectedId,
                              selectedTileColor: _kGreen.withValues(alpha: 0.1),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Static dropdown ────────────────────────────────────────────────────────
  Widget _staticDrop(
      {required String label,
      required String hint,
      required List<Map<String, String>> items,
      required String value,
      required void Function(String) onChanged}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _label(label),
      DropdownButtonFormField<String>(
        value: value.isEmpty ? null : value,
        hint: Text(hint,
            style: const TextStyle(color: Colors.grey, fontSize: 13)),
        decoration: _dec(''),
        isExpanded: true,
        items: items
            .map((e) => DropdownMenuItem(
                value: e['value'],
                child: Text(e['label']!, style: const TextStyle(fontSize: 13))))
            .toList(),
        onChanged: (v) => v != null ? onChanged(v) : null,
      ),
    ]);
  }

  // ── Image picker tile ──────────────────────────────────────────────────────
  Widget _imgPicker(
      {required String label,
      required Rx<XFile?> currentRx,
      required void Function(bool) onPick,
      bool cropSquare = false}) {
    // Profile photo: BoxFit.cover (square crop already done)
    // Document: BoxFit.contain so the ENTIRE document is visible without cropping
    final double containerHeight = cropSquare ? 160 : 180;
    final BoxFit imgFit = cropSquare ? BoxFit.cover : BoxFit.contain;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _label(label),
      if (cropSquare)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            "Upload a square image (1:1 ratio)".tr,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      Obx(() {
        final current = currentRx.value;
        return GestureDetector(
          onTap: () => _showPickSheet(onPick),
          child: Container(
            height: containerHeight,
            width: double.infinity,
            decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.25))),
            child: current == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.upload_file, color: _kGreen, size: 30),
                      const SizedBox(height: 6),
                      Text("Tap to upload".tr,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12)),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(
                          File(current.path),
                          fit: imgFit,
                          width: double.infinity,
                          height: containerHeight,
                        ),
                        // Edit icon overlay
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                                color: _kGreen, shape: BoxShape.circle),
                            child: const Icon(Icons.edit,
                                color: Colors.white, size: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        );
      }),
    ]);
  }

  void _showPickSheet(void Function(bool) onPick) {
    showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
        builder: (sheetContext) => SafeArea(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(
                  leading: const Icon(Icons.camera_alt, color: _kGreen),
                  title: Text("Take from Camera".tr),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      onPick(true);
                    });
                  }),
              ListTile(
                  leading: const Icon(Icons.photo_library, color: _kGreen),
                  title: Text("Choose from Gallery".tr),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      onPick(false);
                    });
                  }),
            ])));
  }

  // ── Open map ───────────────────────────────────────────────────────────────
  Future<void> _openMap() async {
    final result = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) =>
                const MapScreen(mapKey: AppConstants.MAPS_API_KEY)));
    if (result != null && result is Map) {
      setState(() {
        c.areaNameCtrl.text = result['address'] ?? '';
        c.cityCtrl.text = result['city'] ?? '';
        c.pinCodeCtrl.text = result['pincode'] ?? '';
        c.stateCtrl.text = result['state'] ?? '';
      });
    }
  }

  // ── Summary dialog ─────────────────────────────────────────────────────────
  void _showSummary() {
    if (!c.validate()) return;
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

                      // Personal Information
                      // _summarySection("Personal Information".tr),
                      _sRow(
                          "Full Name".tr,
                          "${c.fullNameCtrl.text.trim()} ${c.lastNameCtrl.text.trim()}"
                              .trim()),
                      _sRow("Mobile No.".tr, c.phoneCtrl.text.trim()),
                      _sRow(
                          "Gender".tr,
                          _genderOptions.firstWhere(
                              (e) => e['value'] == c.selectedGender.value,
                              orElse: () =>
                                  {'label': c.selectedGender.value})['label']!),
                      _sRow("Profile Type (Optional)".tr,
                          c.selectedProfileType.value),
                      _sRow(
                          "Education (Optional)".tr, c.selectedEducation.value),
                      _sRow("Date of Birth (Optional)".tr, c.dobDisplay),
                      const SizedBox(height: 12),

                      // Address Information
                      // _summarySection("Address Information".tr),
                      _sRow("Address".tr, c.areaNameCtrl.text.trim()),
                      _sRow("PinCode".tr, c.pinCodeCtrl.text.trim()),
                      _sRow("City".tr, c.cityCtrl.text.trim()),
                      _sRow("State".tr, c.stateCtrl.text.trim()),
                      _sRow("Landmark".tr, c.landmarkCtrl.text.trim()),
                      const SizedBox(height: 12),

                      // Document Information
                      // _summarySection("Document Information".tr),
                      _sRow(
                          "Ownership Type".tr,
                          _ownershipOptions.firstWhere(
                              (e) => e['value'] == c.selectedOwnership.value,
                              orElse: () => {
                                    'label': c.selectedOwnership.value
                                  })['label']!),
                      _sRow(
                          "Fee Type".tr,
                          _feeType.firstWhere(
                              (e) => e['value'] == c.feeType.value,
                              orElse: () =>
                                  {'label': c.feeType.value})['label']!),
                      if (c.selectedDocName.value.isNotEmpty)
                        _sRow(
                            "Document Name (Optional)".tr,
                            _docOptions.firstWhere(
                                (e) => e['value'] == c.selectedDocName.value,
                                orElse: () => {
                                      'label': c.selectedDocName.value
                                    })['label']!),

                      const Divider(height: 20),
                      const SizedBox(height: 12),
                      Text("Do you want to submit this request?".tr,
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
                                          final ok = await c.submitRequest();
                                          if (ok) {
                                            Get.back(); // close dialog
                                            Get.offUntil(
                                                GetPageRoute(
                                                    page: () => NearbyMosque(
                                                        appBackButton: true)),
                                                (route) => route.isFirst);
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
                                ))),
                      ]),
                    ],
                  )),
            ));
  }

  Widget _summarySection(String title) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title,
          style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.bold, color: _kGreen)));

  Widget _sRow(String label, String val) {
    if (val.isEmpty) return const SizedBox.shrink();
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 110,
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
    return Obx(() {
      final bool showDocBack = c.selectedDocName.value.isNotEmpty &&
          c.selectedDocName.value != 'Pan Card';
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ── Personal Info ──────────────────────────────────────────────────
        _sectionTitle("Personal Information".tr),

        _label("Full Name".tr),
        // TextField(
        //     controller: c.fullNameCtrl,
        //     inputFormatters: [
        //       FilteringTextInputFormatter.allow(
        //         RegExp(r"[\p{L}]+", unicode: true),
        //       ),
        //     ],
        //     decoration: _dec("Enter Full Name".tr)),
        // _gap(),
        TextField(
          controller: c.fullNameCtrl,
          // inputFormatters: [
          //   // 1. Sirf Letters aur Spaces allow karne ke liye
          //   FilteringTextInputFormatter.allow(
          //     RegExp(r"[\p{L}\s]+", unicode: true),
          //   ),
          //   // 2. Shuruat mein space rokne ke liye
          //   FilteringTextInputFormatter.deny(
          //     RegExp(r"^\s+"),
          //   ),
          // ],
          decoration: _dec("Enter Full Name".tr),
        ),
        // _label("Last Name".tr),
        // TextField(
        //     controller: c.lastNameCtrl, decoration: _dec("Enter Last Name".tr)),
        // _gap(),
        _label("Mobile No.".tr),
        TextField(
            controller: c.phoneCtrl,
            maxLength: 10,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            keyboardType: TextInputType.phone,
            decoration: _dec("+91 XXXXXXXXXX".tr)),
        _gap(),
        _staticDrop(
            label: "Gender".tr,
            hint: "Select Gender".tr,
            items: _genderOptions,
            value: c.selectedGender.value,
            onChanged: (v) => c.selectedGender.value = v),
        _gap(),
        _apiDropSearchable(
            label: "Profile Type (Optional)".tr,
            hint: "Select Profile Type".tr,
            items: c.profileTypes,
            selectedId: c.selectedProfileTypeId.value,
            onChanged: (item) {
              c.selectedProfileType.value = item.name;
              c.selectedProfileTypeId.value = item.id;
            }),
        if (c.selectedProfileType.value.toLowerCase() == 'other') ...[
          _gap(),
          _label("Other Profile Type".tr),
          TextField(
              controller: c.otherProfileTypeCtrl,
              decoration: _dec("Enter other profile type".tr)),
        ],
        _gap(),
        _apiDropSearchable(
            label: "Education (Optional)".tr,
            hint: "Select Education".tr,
            items: c.educationList,
            selectedId: c.selectedEducationId.value,
            onChanged: (item) {
              c.selectedEducation.value = item.name;
              c.selectedEducationId.value = item.id;
            }),
        _gap(),

        // DOB
        _label("Date of Birth (Optional)".tr),
        GestureDetector(
          onTap: () async {
            final d = await showDatePicker(
                context: context,
                initialDate: c.selectedDob.value ??
                    DateTime.now().subtract(const Duration(days: 365 * 18)),
                firstDate: DateTime(1940),
                lastDate: DateTime.now(),
                builder: (ctx, child) => Theme(
                    data: Theme.of(ctx).copyWith(
                        colorScheme: const ColorScheme.light(
                            primary: _kGreen, onPrimary: Colors.white)),
                    child: child!));
            if (d != null) c.selectedDob.value = d;
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.25))),
            child: Row(children: [
              Expanded(
                  child: Text(
                      c.selectedDob.value != null
                          ? c.dobDisplay
                          : "Select Date of Birth".tr,
                      style: TextStyle(
                          fontSize: 13,
                          color: c.selectedDob.value != null
                              ? Theme.of(context).textTheme.bodyLarge?.color
                              : Colors.grey))),
              const Icon(Icons.calendar_today_outlined,
                  color: _kGreen, size: 18),
            ]),
          ),
        ),
        _gap(20),

        // ── Address ────────────────────────────────────────────────────────
        _sectionTitle("Address (Optional)".tr),

        _label("Address (Optional)".tr),
        GestureDetector(
          onTap: _openMap,
          child: AbsorbPointer(
              child: TextField(
                  controller: c.areaNameCtrl,
                  decoration: _dec("Address".tr,
                      suffix: const Icon(Icons.map_outlined,
                          color: _kGreen, size: 20)))),
        ),
        _gap(),

        _label("PinCode (Optional)".tr),
        TextField(
            controller: c.pinCodeCtrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: _dec("Select PinCode".tr)),
        _gap(),

        _label("City (Optional)".tr),
        TextField(controller: c.cityCtrl, decoration: _dec("Select City".tr)),
        _gap(),

        // _label("District".tr),
        // TextField(controller: c.districtCtrl, decoration: _dec("District".tr)),
        // _gap(),

        _label("State (Optional)".tr),
        TextField(controller: c.stateCtrl, decoration: _dec("Select State".tr)),
        _gap(),

        _label("Landmark (Optional)".tr),
        TextField(
            controller: c.landmarkCtrl, decoration: _dec("Select Landmark".tr)),
        _gap(20),

        // ── Document ───────────────────────────────────────────────────────
        _sectionTitle("Document Details (Optional)".tr),

        _staticDrop(
            label: "Ownership Type".tr,
            hint: "Select Ownership Type".tr,
            items: _ownershipOptions,
            value: c.selectedOwnership.value,
            onChanged: (v) => c.selectedOwnership.value = v),
        _gap(),
        _staticDrop(
            label: "Fee Type (Optional)".tr,
            hint: "Select Fee Type".tr,
            items: _feeType,
            value: c.feeType.value,
            onChanged: (v) => c.feeType.value = v),
        _gap(),

        _staticDrop(
            label: "Document Name (Optional)".tr,
            hint: "Select Document".tr,
            items: _docOptions,
            value: c.selectedDocName.value,
            onChanged: (v) {
              c.selectedDocName.value = v;
              c.docFrontFile.value = null;
              c.docBackFile.value = null;
            }),
        _gap(20),
        if (c.selectedDocName.value.isNotEmpty) ...[
          _imgPicker(
              label: c.selectedDocName.value == 'Pan Card'
                  ? "Document (Front)".tr
                  : "Document Front".tr,
              currentRx: c.docFrontFile,
              onPick: (fc) => c.pickDocFront(fromCamera: fc)),
          _gap(),
        ],

        if (showDocBack) ...[
          _imgPicker(
              label: "Document Back".tr,
              currentRx: c.docBackFile,
              onPick: (fc) => c.pickDocBack(fromCamera: fc)),
          _gap(20),
        ],

        // ── Photos ─────────────────────────────────────────────────────────
        _sectionTitle("Photos".tr),

        _imgPicker(
            label: "Profile Photo (Optional)".tr,
            currentRx: c.photoFile,
            onPick: (fc) => c.pickPhoto(fromCamera: fc),
            cropSquare: true),
        _gap(),

        _gap(10),

        // ── Submit ─────────────────────────────────────────────────────────
        PrimaryBtn(title: "Submit Request".tr, onPressed: _showSummary),
        _gap(20),
      ]);
    });
  }
}
