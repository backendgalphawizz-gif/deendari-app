// ignore_for_file: deprecated_member_use
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:get/get.dart';

import '../../../controller/addto_member_controller.dart';
import '../../../helper/image_picker_helper.dart';
import '../profile/MapScreen.dart';
import '../../../util/app_constants.dart';

const Color _kGreen = Color(0xFF065B24);

class AddFamilyMemberScreen extends StatefulWidget {
  final int trustId;
  final FamilyListMember? existingMember;
  const AddFamilyMemberScreen({
    super.key,
    this.trustId = 0,
    this.existingMember,
  });

  @override
  State<AddFamilyMemberScreen> createState() => _AddFamilyMemberScreenState();
}

class _AddFamilyMemberScreenState extends State<AddFamilyMemberScreen> {
  late final AddFamilyMemberController ctrl;
  late final String _tag;
  bool _isFormModified = false;

  void _markModified() {
    if (mounted && !_isFormModified) {
      setState(() {
        _isFormModified = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // Unique tag so each session gets its own controller instance
    _tag = widget.existingMember != null
        ? 'edit_${widget.existingMember!.id}_${DateTime.now().millisecondsSinceEpoch}'
        : 'add_${DateTime.now().millisecondsSinceEpoch}';
    ctrl = Get.put(AddFamilyMemberController(), tag: _tag);
    ctrl.trustId = widget.trustId;

    if (widget.existingMember == null) {
      // Add mode — clear any leftover state
      ctrl.resetForAddMode();
    } else {
      // Edit mode — schedule prefill; applied immediately if dropdowns are
      // already loaded, or queued to run after fetchDropdowns() finishes
      ctrl.schedulePrefill(widget.existingMember!);
    }
  }

  @override
  void dispose() {
    // Delete controller when screen closes to free memory
    Get.delete<AddFamilyMemberController>(tag: _tag, force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              color: Colors.grey.withOpacity(0.3),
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
          Text(
            "Family Member".tr,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
          ),
        ]),
      )),
    );
  }
}

// ── Form body ─────────────────────────────────────────────────────────────────
class _FormBody extends StatefulWidget {
  final AddFamilyMemberController ctrl;
  const _FormBody({required this.ctrl});

  @override
  State<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends State<_FormBody> {
  AddFamilyMemberController get c => widget.ctrl;

  final List<Map<String, String>> _genderOptions = [
    {'value': 'Male', 'label': 'male'.tr},
    {'value': 'Female', 'label': 'female'.tr},
    {'value': 'Other', 'label': 'other'.tr},
  ];
  final List<Map<String, String>> _docOptions = [
    {'value': 'Pan Card', 'label': 'Pan Card'.tr},
    {'value': 'Aadhar Card', 'label': 'Aadhar Card'.tr},
    {'value': 'Voting Card', 'label': 'Voting Card'.tr},
  ];

  // Access the parent state to call _markModified
  _AddFamilyMemberScreenState? get _parentState =>
      context.findAncestorStateOfType<_AddFamilyMemberScreenState>();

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

  Widget _uploadPlaceholder() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.upload_file, color: _kGreen, size: 30),
          const SizedBox(height: 6),
          Text("Tap to upload".tr,
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      );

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

  // ── API dropdown ──────────────────────────────────────────────────────────
  Widget _apiDropSearchable(
      {required String label,
      required String hint,
      required List<DropdownFamilyItem> items,
      required int selectedId,
      required void Function(DropdownFamilyItem) onChanged}) {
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
                              orElse: () =>
                                  DropdownFamilyItem(id: 0, name: hint))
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

  void _showSearchableDropdown(List<DropdownFamilyItem> items, int selectedId,
      void Function(DropdownFamilyItem) onChanged) {
    List<DropdownFamilyItem> filtered = items;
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
                                _parentState?._markModified();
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

  // ── API dropdown ──────────────────────────────────────────────────────────
  Widget _apiDrop({
    required String label,
    required String hint,
    required List<DropdownFamilyItem> items,
    required int selectedId,
    required void Function(DropdownFamilyItem) onChanged,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _label(label),
      DropdownButtonFormField<int>(
        value: selectedId == 0 ? null : selectedId,
        hint: Text(hint,
            style: const TextStyle(color: Colors.grey, fontSize: 13)),
        decoration: _dec(''),
        isExpanded: true,
        items: items
            .map((e) => DropdownMenuItem(
                value: e.id,
                // Display API-provided name through the translation system so
                // it will show localized text if a matching key exists in
                // the language JSON files (en/hi/ur). If no key exists it
                // will fall back to the original string.
                child: Text(e.name.tr, style: const TextStyle(fontSize: 13))))
            .toList(),
        onChanged: (v) {
          _parentState?._markModified();
          if (v != null) onChanged(items.firstWhere((e) => e.id == v));
        },
      ),
    ]);
  }

  // ── Static dropdown ───────────────────────────────────────────────────────
  Widget _staticDrop({
    required String label,
    required String hint,
    required List<Map<String, String>> items,
    required String value,
    required void Function(String) onChanged,
  }) {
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
        onChanged: (v) {
          _parentState?._markModified();
          if (v != null) onChanged(v);
        },
      ),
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

  /// Pick profile photo from camera or gallery and crop to square (1:1)
  Future<void> _pickAndCropProfilePhoto(bool fromCamera) async {
    try {
      final XFile? pickedFile = await ImagePickerHelper.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 90,
      );
      if (pickedFile == null) return;

      // Crop to square (1:1 aspect ratio)
      final CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Profile Photo'.tr,
            toolbarColor: _kGreen,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Crop Profile Photo'.tr,
            aspectRatioLockDimensionSwapEnabled: true,
            resetAspectRatioEnabled: false,
          ),
        ],
      );

      if (croppedFile != null) {
        final compressed = await FlutterImageCompress.compressAndGetFile(
          croppedFile.path,
          '${croppedFile.path}_cropped_${DateTime.now().millisecondsSinceEpoch}.jpg',
          quality: 85,
        );
        if (compressed != null) {
          c.photoFile.value = XFile(compressed.path);
        } else {
          // fallback: use cropped file directly
          c.photoFile.value = XFile(croppedFile.path);
        }
      }
    } catch (e) {
      debugPrint('Error picking/cropping photo: $e');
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
                          child: Text(
                        c.editMemberId != null
                            ? "Update Member".tr
                            : "Add Member".tr,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _kGreen),
                      )),
                      const SizedBox(height: 16),
                      const Divider(),

                      // Personal Information
                      // _summarySection("Personal Information".tr),
                      _sRow("Full Name".tr, c.fullNameCtrl.text.trim()),
                      _sRow("Mobile No.".tr, c.phoneCtrl.text.trim()),
                      _sRow(
                          "Gender".tr,
                          _genderOptions.firstWhere(
                              (e) => e['value'] == c.selectedGender.value,
                              orElse: () =>
                                  {'label': c.selectedGender.value})['label']!),
                      _sRow("Relation".tr, c.selectedRelation.value),
                      _sRow(
                          "Profile Type (Optional)".tr,
                          c.isOtherProfileType.value
                              ? c.otherProfileTypeCtrl.text.trim().isNotEmpty
                                  ? c.otherProfileTypeCtrl.text.trim()
                                  : c.selectedProfileType.value
                              : c.selectedProfileType.value),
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
                      const SizedBox(height: 12),
                      // Document Information
                      if (c.selectedDocName.value.isNotEmpty)
                        _summarySection("Document Information".tr),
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
                      Text("Do you want to submit this?".tr,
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
                                          Get.back();
                                          final ok =
                                              await c.submitFamilyMember();
                                          if (ok) {
                                            Get.back(result: true);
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
      final c = widget.ctrl;
      final showDocBack = c.selectedDocName.value.isNotEmpty &&
          c.selectedDocName.value != 'Pan Card';
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ── Personal Info ──────────────────────────────────────────────────
        _sectionTitle("Personal Information".tr),

        _label("Full Name".tr),
        TextField(
            controller: c.fullNameCtrl,
            onTap: () {
              _parentState?._markModified();
            },
            // Allow only Unicode letters (all languages). No spaces or special characters.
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
            decoration: _dec("Enter Full Name".tr)),
        _gap(),
        // _label("Last Name".tr),
        // TextField(
        //     controller: c.lastNameCtrl, decoration: _dec("Enter Last Name".tr)),
        // _gap(),
        _label("Mobile No.".tr),
        TextField(
            controller: c.phoneCtrl,
            // readOnly: true,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
            maxLength: 10,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: _dec("+91 XXXXXXXXXX").copyWith(
              fillColor: Theme.of(context).disabledColor.withValues(alpha: 0.1),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      BorderSide(color: Colors.grey.withValues(alpha: 0.1))),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      BorderSide(color: Colors.grey.withValues(alpha: 0.1))),
            )),
        _gap(),
        // _label("Password".tr),
        // TextField(
        //     controller: c.passwordCtrl,
        //     obscureText: true,
        //     decoration: _dec("Enter password".tr)),
        // _gap(),
        _staticDrop(
            label: "Gender".tr,
            hint: "Select Gender".tr,
            items: _genderOptions,
            value: c.selectedGender.value,
            onChanged: (v) => c.selectedGender.value = v),
        _gap(),
        // ── Relation from API ──────────────────────────────────────────────
        _apiDrop(
            label: "Relation".tr,
            hint: "Select Relation".tr,
            items: c.relationList,
            selectedId: c.selectedRelationId.value,
            onChanged: (item) {
              c.selectedRelation.value = item.name;
              c.selectedRelationId.value = item.id;
            }),
        _gap(),
        _apiDropSearchable(
            label: "Profile Type (Optional)".tr,
            hint: "Select Profile Type".tr,
            items: c.profileTypes,
            selectedId: c.selectedProfileTypeId.value,
            onChanged: (item) {
              c.selectedProfileType.value = item.name;
              c.selectedProfileTypeId.value = item.id;
              c.isOtherProfileType.value = item.name.toLowerCase() == 'other';
              _parentState?._markModified();
            }),
        _gap(),

        Obx(() {
          if (c.isOtherProfileType.value) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label("Other Profile Type".tr),
                TextField(
                  controller: c.otherProfileTypeCtrl,
                  onTap: () => _parentState?._markModified(),
                  decoration: _dec("Enter other profile type".tr),
                ),
                _gap(),
              ],
            );
          }
          return const SizedBox.shrink();
        }),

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
          onTap: () {
            _parentState?._markModified();
            _openMap();
          },
          child: AbsorbPointer(
              child: TextField(
                  controller: c.areaNameCtrl,
                  decoration: _dec("Tap to pick address".tr,
                      suffix: const Icon(Icons.map_outlined,
                          color: _kGreen, size: 20)))),
        ),
        _gap(),

        _label("PinCode (Optional)".tr),
        TextField(
            controller: c.pinCodeCtrl,
            onTap: () {
              _parentState?._markModified();
            },
            keyboardType: TextInputType.number,
            maxLength: 6,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: _dec("Select PinCode".tr)),
        _gap(),

        _label("City (Optional)".tr),
        TextField(
            controller: c.cityCtrl,
            onTap: () {
              _parentState?._markModified();
            },
            decoration: _dec("Select City".tr)),
        _gap(),

        // _label("District".tr),
        // TextField(controller: c.districtCtrl, decoration: _dec("District".tr)),
        // _gap(),

        _label("State (Optional)".tr),
        TextField(
            controller: c.stateCtrl,
            onTap: () {
              _parentState?._markModified();
            },
            decoration: _dec("Select State".tr)),
        _gap(20),

        // ── Document ───────────────────────────────────────────────────────
        _sectionTitle("Document Details (Optional)".tr),

        // _staticDrop(
        //     label: "Ownership Type".tr,
        //     hint: "Select Ownership Type".tr,
        //     items: _ownershipOptions,
        //     value: c.selectedOwnership.value,
        //     onChanged: (v) => c.selectedOwnership.value = v),
        // _gap(),

        _staticDrop(
            label: "Document Name (Optional)".tr,
            hint: "Select Document".tr,
            items: _docOptions,
            value: c.selectedDocName.value,
            onChanged: (v) {
              c.selectedDocName.value = v;
              c.docFrontFile.value = null;
              c.docBackFile.value = null;
              // keep existing URLs — user may not re-upload in edit mode
            }),
        _gap(20),

        if (c.selectedDocName.value.isNotEmpty) ...[
          // Doc Front — show existing URL if no new file picked
          _label(c.selectedDocName.value == 'Pan Card'
              ? "Document (Front)".tr
              : "Document Front".tr),
          Obx(() {
            final hasNew = c.docFrontFile.value != null;
            final hasUrl = c.existingDocFrontUrl.value.isNotEmpty;
            return GestureDetector(
              onTap: () =>
                  _showPickSheet((fc) => c.pickDocFront(fromCamera: fc)),
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: Colors.grey.withValues(alpha: 0.25))),
                child: hasNew
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              File(c.docFrontFile.value!.path),
                              fit: BoxFit.contain,
                              width: double.infinity,
                              height: 180,
                            ),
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
                        ))
                    : hasUrl
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  c.existingDocFrontUrl.value,
                                  fit: BoxFit.contain,
                                  width: double.infinity,
                                  height: 180,
                                  errorBuilder: (_, __, ___) =>
                                      _uploadPlaceholder(),
                                ),
                                Positioned(
                                  bottom: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                        color: _kGreen, shape: BoxShape.circle),
                                    child: const Icon(Icons.camera_alt,
                                        color: Colors.white, size: 14),
                                  ),
                                ),
                              ],
                            ))
                        : _uploadPlaceholder(),
              ),
            );
          }),
          _gap(),
        ],

        if (showDocBack) ...[
          // Doc Back — show existing URL if no new file picked
          _label("Document Back".tr),
          Obx(() {
            final hasNew = c.docBackFile.value != null;
            final hasUrl = c.existingDocBackUrl.value.isNotEmpty;
            return GestureDetector(
              onTap: () =>
                  _showPickSheet((fc) => c.pickDocBack(fromCamera: fc)),
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: Colors.grey.withValues(alpha: 0.25))),
                child: hasNew
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              File(c.docBackFile.value!.path),
                              fit: BoxFit.contain,
                              width: double.infinity,
                              height: 180,
                            ),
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
                        ))
                    : hasUrl
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  c.existingDocBackUrl.value,
                                  fit: BoxFit.contain,
                                  width: double.infinity,
                                  height: 180,
                                  errorBuilder: (_, __, ___) =>
                                      _uploadPlaceholder(),
                                ),
                                Positioned(
                                  bottom: 8,
                                  right: 8,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                        color: _kGreen, shape: BoxShape.circle),
                                    child: const Icon(Icons.camera_alt,
                                        color: Colors.white, size: 14),
                                  ),
                                ),
                              ],
                            ))
                        : _uploadPlaceholder(),
              ),
            );
          }),
          _gap(20),
        ],

        // ── Photos ─────────────────────────────────────────────────────────
        _sectionTitle("Photos".tr),

        _label("Profile Photo (Optional)".tr),
        // Tag for user guidance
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

        Builder(builder: (_) {
          return Obx(() {
            final hasNewFile = c.photoFile.value != null;
            final hasExistingUrl = c.existingPhotoUrl.value.isNotEmpty;
            return GestureDetector(
              onTap: () => _showPickSheet((fc) => _pickAndCropProfilePhoto(fc)),
              child: Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: Colors.grey.withValues(alpha: 0.25))),
                child: hasNewFile
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              File(c.photoFile.value!.path),
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 160,
                            ),
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: _kGreen,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : hasExistingUrl
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Stack(fit: StackFit.expand, children: [
                              Image.network(
                                c.existingPhotoUrl.value,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: 160,
                                errorBuilder: (_, __, ___) =>
                                    _uploadPlaceholder(),
                              ),
                              Positioned(
                                bottom: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: _kGreen,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ]),
                          )
                        : _uploadPlaceholder(),
              ),
            );
          });
        }),
        _gap(),

        // if (c.selectedDocName.value.isNotEmpty) ...[
        //   _imgPicker(
        //       label: c.selectedDocName.value == 'Pan Card'
        //           ? "Document (Front)".tr
        //           : "Document Front".tr,
        //       current: c.docFrontFile.value,
        //       onPick: (fc) => c.pickDocFront(fromCamera: fc)),
        //   _gap(),
        // ],
        //
        // if (showDocBack) ...[
        //   _imgPicker(
        //       label: "Document Back".tr,
        //       current: c.docBackFile.value,
        //       onPick: (fc) => c.pickDocBack(fromCamera: fc)),
        //   _gap(20),
        // ],

        _gap(10),

        // ── Submit ─────────────────────────────────────────────────────────
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: (c.editMemberId != null &&
                    _parentState != null &&
                    !_parentState!._isFormModified)
                ? null
                : _showSummary,
            style: ElevatedButton.styleFrom(
              backgroundColor: (c.editMemberId != null &&
                      _parentState != null &&
                      !_parentState!._isFormModified)
                  ? Colors.grey[400]
                  : _kGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              c.editMemberId != null ? "Update Member".tr : "Add Member".tr,
              style: TextStyle(
                color: (c.editMemberId != null &&
                        _parentState != null &&
                        !_parentState!._isFormModified)
                    ? Colors.grey[600]
                    : Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        _gap(20),
      ]);
    });
  }
}
