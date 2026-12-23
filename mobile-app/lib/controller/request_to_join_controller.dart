import 'package:dio/dio.dart' as dio_lib;
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../helper/image_picker_helper.dart';

import '../helper/auth_interceptor.dart';
import '../util/app_constants.dart';
import '../util/shard_prefrences.dart';
import '../widgets/ToastMessages.dart';

class DropdownItem {
  final int id;
  final String name;
  DropdownItem({required this.id, required this.name});
}

class RequestToJoinController extends GetxController {
  // ── Text controllers ─────────────────────────────────────────────────────
  final fullNameCtrl = TextEditingController();
  final lastNameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final areaNameCtrl = TextEditingController();
  final pinCodeCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final districtCtrl = TextEditingController();
  final stateCtrl = TextEditingController();
  final landmarkCtrl = TextEditingController();
  final otherProfileTypeCtrl = TextEditingController();

  // ── Observables ───────────────────────────────────────────────────────────
  RxString selectedGender = ''.obs;
  RxString selectedProfileType = ''.obs;
  RxInt selectedProfileTypeId = 0.obs;
  RxString selectedEducation = ''.obs;
  RxInt selectedEducationId = 0.obs;
  RxString selectedOwnership = ''.obs;
  RxString feeType = ''.obs;
  RxString selectedDocName = ''.obs;
  Rx<DateTime?> selectedDob = Rx<DateTime?>(null);

  Rx<XFile?> photoFile = Rx<XFile?>(null);
  Rx<XFile?> docFrontFile = Rx<XFile?>(null);
  Rx<XFile?> docBackFile = Rx<XFile?>(null);

  RxList<DropdownItem> profileTypes = <DropdownItem>[].obs;
  RxList<DropdownItem> educationList = <DropdownItem>[].obs;

  RxBool isLoadingDropdowns = false.obs;
  RxBool isSubmitting = false.obs;

  // Mosque id passed from caller
  int mosqueId = 0;

  @override
  void onInit() {
    super.onInit();
    fetchDropdowns();
    // Load logged-in user's basic info to prefill form fields
    loadUserData();
  }

  Future<void> loadUserData() async {
    try {
      final storage = GetStorage();
      final user = storage.read(SharedPre.userData);
      if (user != null) {
        fullNameCtrl.text = user['full_name'] ?? user['first_name'] ?? '';
        phoneCtrl.text = user['phone'] ?? '';
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  @override
  void onClose() {
    fullNameCtrl.dispose();
    lastNameCtrl.dispose();
    phoneCtrl.dispose();
    areaNameCtrl.dispose();
    pinCodeCtrl.dispose();
    cityCtrl.dispose();
    districtCtrl.dispose();
    stateCtrl.dispose();
    landmarkCtrl.dispose();
    otherProfileTypeCtrl.dispose();
    super.onClose();
  }

  // ── Fetch dropdowns ───────────────────────────────────────────────────────
  Future<void> fetchDropdowns() async {
    try {
      isLoadingDropdowns.value = true;
      final token = await SharedPre.getStringValue(SharedPre.userToken);
      final d = DioFactory.create();
      final resp = await d.get(
        '${AppConstants.BASE_URL}/api/dropdowns',
        options: dio_lib.Options(headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        }),
      );
      if (resp.statusCode == 200 && resp.data['status'] == true) {
        final data = resp.data['data'];
        profileTypes.value = (data['profile_type'] as List)
            .map((e) => DropdownItem(id: e['id'], name: e['name']))
            .toList();
        educationList.value = (data['education'] as List)
            .map((e) => DropdownItem(id: e['id'], name: e['name']))
            .toList();
      }
    } catch (e) {
      print('Dropdown fetch error: $e');
    } finally {
      isLoadingDropdowns.value = false;
    }
  }

  // ── Image pickers ─────────────────────────────────────────────────────────
  Future<void> pickPhoto({required bool fromCamera}) async {
    try {
      final XFile? picked = await ImagePickerHelper.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 90,
      );
      if (picked == null) return;

      // Crop to square (1:1)
      final CroppedFile? cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Profile Photo'.tr,
            toolbarColor: const Color(0xFF065B24),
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

      if (cropped != null) {
        final compressed = await FlutterImageCompress.compressAndGetFile(
          cropped.path,
          '${cropped.path}_c_${DateTime.now().millisecondsSinceEpoch}.jpg',
          quality: 85,
        );
        photoFile.value =
            XFile(compressed != null ? compressed.path : cropped.path);
      }
    } catch (e) {
      debugPrint('pickPhoto error: $e');
    }
  }

  Future<void> pickDocFront({required bool fromCamera}) async {
    final img = await ImagePickerHelper.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 70,
    );
    if (img != null) docFrontFile.value = img;
  }

  Future<void> pickDocBack({required bool fromCamera}) async {
    final img = await ImagePickerHelper.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 70,
    );
    if (img != null) docBackFile.value = img;
  }

  // ── DOB ───────────────────────────────────────────────────────────────────
  String get dobFormatted {
    if (selectedDob.value == null) return '';
    final d = selectedDob.value!;
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  String get dobDisplay {
    if (selectedDob.value == null) return '';
    final d = selectedDob.value!;
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  // ── Validate ──────────────────────────────────────────────────────────────
  bool validate() {
    if (fullNameCtrl.text.trim().isEmpty) {
      ToastMessage.show('Please enter full name'.tr);
      return false;
    }
    if (phoneCtrl.text.trim().isEmpty) {
      ToastMessage.show('Please enter mobile number'.tr);
      return false;
    }
    if (phoneCtrl.text.trim().length != 10) {
      ToastMessage.show('Please enter a valid 10-digit mobile number'.tr);
      return false;
    }
    if (selectedGender.value.isEmpty) {
      ToastMessage.show('Please select gender'.tr);
      return false;
    }
    // PinCode is optional — but if entered it must be exactly 6 digits
    final pin = pinCodeCtrl.text.trim();
    if (pin.isNotEmpty && pin.length != 6) {
      ToastMessage.show('Please enter a valid 6-digit pin code'.tr);
      return false;
    }
    // if (selectedProfileTypeId.value == 0) {
    //   ToastMessage.show('Please select profile type'.tr);
    //   return false;
    // }
    // if (selectedEducationId.value == 0) {
    //   ToastMessage.show('Please select education'.tr);
    //   return false;
    // }
    // if (selectedDob.value == null) {
    //   ToastMessage.show('Please select date of birth'.tr);
    //   return false;
    // }
    // if (areaNameCtrl.text.trim().isEmpty) {
    //   ToastMessage.show('Please enter address'.tr);
    //   return false;
    // }
    // if (pinCodeCtrl.text.trim().isEmpty) {
    //   ToastMessage.show('Please enter pin code'.tr);
    //   return false;
    // }
    // if (pinCodeCtrl.text.trim().length != 6) {
    //   ToastMessage.show('Please enter a valid 6-digit pin code'.tr);
    //   return false;
    // }
    // if (cityCtrl.text.trim().isEmpty) {
    //   ToastMessage.show('Please enter city'.tr);
    //   return false;
    // }
    // if (stateCtrl.text.trim().isEmpty) {
    //   ToastMessage.show('Please enter state'.tr);
    //   return false;
    // }
    // if (landmarkCtrl.text.trim().isEmpty) {
    //   ToastMessage.show('please_enter_landmark'.tr);
    //   return false;
    // }
    if (selectedOwnership.value.isEmpty) {
      ToastMessage.show('Please select ownership type'.tr);
      return false;
    }
    if (selectedDocName.value.isNotEmpty && docFrontFile.value == null) {
      ToastMessage.show('Please upload document'.tr);
      return false;
    }
    if (selectedDocName.value.isNotEmpty &&
        selectedDocName.value != 'Pan Card' &&
        docBackFile.value == null) {
      ToastMessage.show('Please upload document back'.tr);
      return false;
    }
    // if (feeType.value.isEmpty) {
    //   ToastMessage.show('Please select fee type'.tr);
    //   return false;
    // }
    return true;
  }

  void _putField(
      List<MapEntry<String, String>> fields, String key, String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    fields.add(MapEntry(key, trimmed));
  }

  String _messageFromResponse(dynamic data) {
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
        if (first != null) return first.toString();
      }
      final message = data['message']?.toString().trim() ?? '';
      if (message.isNotEmpty) return message;
    }
    return 'Error submitting request'.tr;
  }

  // ── Submit API ────────────────────────────────────────────────────────────
  Future<bool> submitRequest() async {
    try {
      isSubmitting.value = true;
      if (mosqueId <= 0) {
        ToastMessage.show('Submission failed'.tr);
        return false;
      }
      final token = await SharedPre.getStringValue(SharedPre.userToken);
      final d = DioFactory.create();

      final formData = dio_lib.FormData();
      final fields = <MapEntry<String, String>>[
        MapEntry('mosque_id', mosqueId.toString()),
        MapEntry('mosque_ids[]', mosqueId.toString()),
        MapEntry('full_name', fullNameCtrl.text.trim()),
        MapEntry('phone', phoneCtrl.text.trim()),
        MapEntry('gender', selectedGender.value.toLowerCase()),
        MapEntry('ownership_type', selectedOwnership.value.toLowerCase()),
      ];
      // Optional values are omitted when blank. An empty date, pin code,
      // or id of 0 is rejected by the API and was shown as a generic error.
      _putField(fields, 'area_name', areaNameCtrl.text);
      _putField(fields, 'pin_code', pinCodeCtrl.text);
      _putField(fields, 'city', cityCtrl.text);
      _putField(fields, 'district', districtCtrl.text);
      _putField(fields, 'state', stateCtrl.text);
      _putField(fields, 'landmark', landmarkCtrl.text);
      _putField(fields, 'fee_type', feeType.value.toLowerCase());
      _putField(fields, 'document_name', selectedDocName.value);
      if (selectedProfileTypeId.value > 0) {
        fields.add(
            MapEntry('profile_type', selectedProfileTypeId.value.toString()));
      }
      if (selectedEducationId.value > 0) {
        fields.add(MapEntry('education', selectedEducationId.value.toString()));
      }
      _putField(fields, 'dob', dobFormatted);
      if (selectedProfileType.value.toLowerCase() == 'other') {
        _putField(fields, 'profile_type_text', otherProfileTypeCtrl.text);
      }
      formData.fields.addAll(fields);
      print('submitjoin:_____${formData.fields}______');

      // Photo
      if (photoFile.value != null) {
        formData.files.add(MapEntry(
          'photo',
          await dio_lib.MultipartFile.fromFile(photoFile.value!.path,
              filename: 'photo.jpg'),
        ));
      }
      // Doc front
      if (docFrontFile.value != null) {
        formData.files.add(MapEntry(
          'document_file[]',
          await dio_lib.MultipartFile.fromFile(docFrontFile.value!.path,
              filename: 'doc_front.jpg'),
        ));
      }
      // Doc back (only for Aadhar / Voting)
      if (docBackFile.value != null && selectedDocName.value != 'Pan Card') {
        formData.files.add(MapEntry(
          'document_file[]',
          await dio_lib.MultipartFile.fromFile(docBackFile.value!.path,
              filename: 'doc_back.jpg'),
        ));
      }

      final resp = await d.post(
        '${AppConstants.BASE_URL}/api/trust/join',
        data: formData,
        options: dio_lib.Options(headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        }),
      );

      final data = resp.data;
      final ok = resp.statusCode == 200 || resp.statusCode == 201;
      if (ok && data is Map && data['status'] == true) {
        ToastMessage.show(
            data['message']?.toString() ?? 'Request submitted'.tr);
        return true;
      }
      ToastMessage.show(ok
          ? (data is Map
              ? (data['message']?.toString() ?? 'Submission failed'.tr)
              : 'Submission failed'.tr)
          : _messageFromResponse(data));
      return false;
    } on dio_lib.DioException catch (e) {
      debugPrint('submitRequest error: $e');
      debugPrint('submitRequest body: ${e.response?.data}');
      ToastMessage.show(_messageFromResponse(e.response?.data));
      return false;
    } catch (e) {
      debugPrint('submitRequest error: $e');
      ToastMessage.show('Error submitting request'.tr);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
