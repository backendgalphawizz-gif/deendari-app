import 'package:dio/dio.dart' as dio_lib;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../helper/image_picker_helper.dart';

import '../helper/auth_interceptor.dart';
import '../util/app_constants.dart';
import '../util/shard_prefrences.dart';
import '../widgets/ToastMessages.dart';

class AddFamilyMemberController extends GetxController {
  // ── Trust id passed from caller ──────────────────────────────────────────
  int trustId = 0;

  // ── Edit mode ────────────────────────────────────────────────────────────
  int? editMemberId;

  // ── Text controllers ─────────────────────────────────────────────────────
  final firstNameCtrl = TextEditingController();
  final fullNameCtrl = TextEditingController();
  final lastNameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final areaNameCtrl = TextEditingController();
  final pinCodeCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final districtCtrl = TextEditingController();
  final stateCtrl = TextEditingController();

  // ── Observables ────────────────────────────────────────────────────────────
  RxString selectedGender = ''.obs;
  RxString selectedRelation = ''.obs; // display name e.g. "Brother"
  RxInt selectedRelationId = 0.obs;
  RxString selectedProfileType = ''.obs;
  RxInt selectedProfileTypeId = 0.obs;
  // "Other" profile type free-text field
  final otherProfileTypeCtrl = TextEditingController();
  RxBool isOtherProfileType = false.obs;
  RxString selectedEducation = ''.obs;
  RxInt selectedEducationId = 0.obs;
  RxString selectedOwnership = ''.obs;
  RxString selectedDocName = ''.obs;
  Rx<DateTime?> selectedDob = Rx<DateTime?>(null);

  Rx<XFile?> photoFile = Rx<XFile?>(null);
  Rx<XFile?> docFrontFile = Rx<XFile?>(null);
  Rx<XFile?> docBackFile = Rx<XFile?>(null);

  // ── Existing photo URL (edit mode — shown when no new file picked) ────────
  RxString existingPhotoUrl = ''.obs;
  RxString existingDocFrontUrl = ''.obs;
  RxString existingDocBackUrl = ''.obs;

  // ── Pending prefill: set before dropdowns load, applied after ────────────
  FamilyListMember? _pendingPrefill;

  // ── Dropdown lists from API ──────────────────────────────────────────────
  RxList<DropdownFamilyItem> profileTypes = <DropdownFamilyItem>[].obs;
  RxList<DropdownFamilyItem> educationList = <DropdownFamilyItem>[].obs;
  RxList<DropdownFamilyItem> relationList = <DropdownFamilyItem>[].obs;

  RxBool isLoadingDropdowns = false.obs;
  RxBool isSubmitting = false.obs;

  // ── Family list ───────────────────────────────────────────────────────────
  RxList<FamilyListMember> familyList = <FamilyListMember>[].obs;
  RxBool isLoadingFamilyList = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDropdowns();
  }

  /// Call this when opening the form in Add mode to clear any leftover state.
  void resetForAddMode() {
    editMemberId = null;
    _pendingPrefill = null;
    existingPhotoUrl.value = '';
    existingDocFrontUrl.value = '';
    existingDocBackUrl.value = '';
    photoFile.value = null;
    docFrontFile.value = null;
    docBackFile.value = null;
    fullNameCtrl.clear();
    firstNameCtrl.clear();
    lastNameCtrl.clear();
    phoneCtrl.clear();
    areaNameCtrl.clear();
    pinCodeCtrl.clear();
    cityCtrl.clear();
    districtCtrl.clear();
    stateCtrl.clear();
    selectedGender.value = '';
    selectedRelation.value = '';
    selectedRelationId.value = 0;
    selectedProfileType.value = '';
    selectedProfileTypeId.value = 0;
    otherProfileTypeCtrl.clear();
    isOtherProfileType.value = false;
    selectedEducation.value = '';
    selectedEducationId.value = 0;
    selectedOwnership.value = '';
    selectedDocName.value = '';
    selectedDob.value = null;
  }

  @override
  void onClose() {
    firstNameCtrl.dispose();
    fullNameCtrl.dispose();
    lastNameCtrl.dispose();
    phoneCtrl.dispose();
    areaNameCtrl.clear();
    pinCodeCtrl.dispose();
    cityCtrl.dispose();
    districtCtrl.dispose();
    stateCtrl.dispose();
    otherProfileTypeCtrl.dispose();
    super.onClose();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  Future<String> get _token async =>
      await SharedPre.getStringValue(SharedPre.userToken);

  dio_lib.Options _authOpts(String token) => dio_lib.Options(headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      });

  // ── Fetch dropdowns ──────────────────────────────────────────────────────
  Future<void> fetchDropdowns() async {
    try {
      isLoadingDropdowns.value = true;
      final token = await _token;
      final resp = await DioFactory.create().get(
        '${AppConstants.BASE_URL}/api/dropdowns',
        options: _authOpts(token),
      );
      if (resp.statusCode == 200 && resp.data['status'] == true) {
        final data = resp.data['data'];
        profileTypes.value = (data['profile_type'] as List)
            .map((e) => DropdownFamilyItem(id: e['id'], name: e['name']))
            .toList();
        educationList.value = (data['education'] as List)
            .map((e) => DropdownFamilyItem(id: e['id'], name: e['name']))
            .toList();
        relationList.value = (data['relation'] as List)
            .map((e) => DropdownFamilyItem(id: e['id'], name: e['name']))
            .toList();
      }
    } catch (e) {
      print('Dropdown error: $e');
    } finally {
      // Apply pending prefill BEFORE setting isLoadingDropdowns = false,
      // so the UI builds with the prefilled values immediately.
      if (_pendingPrefill != null) {
        prefillFromListMember(_pendingPrefill!);
        _pendingPrefill = null;
      }
      isLoadingDropdowns.value = false;
    }
  }

  // ── Fetch family list — GET /api/family/list?mosque_id=X  (token in header) ─
  // mosque_id is REQUIRED — always send it
  Future<List<FamilyListMember>> fetchFamilyList() async {
    try {
      isLoadingFamilyList.value = true;
      final token = await _token;

      final resp = await DioFactory.create().get(
        '${AppConstants.BASE_URL}/api/family/list',
        queryParameters: {'mosque_id': trustId.toString()},
        options: _authOpts(token),
      );

      print('FamilyList[mosque_id=$trustId] response: ${resp.data}');
      if (resp.statusCode == 200) {
        final raw = resp.data;
        List<dynamic> list = [];
        if (raw is List) {
          list = raw;
        } else if (raw is Map && raw['data'] is List) {
          list = raw['data'] as List;
        }
        familyList.value = list
            .map((e) => FamilyListMember.fromJson(e as Map<String, dynamic>))
            .toList();
        print('FamilyList loaded: ${familyList.length} members');
        return familyList;
      }
    } catch (e) {
      print('FamilyList error: $e');
    } finally {
      isLoadingFamilyList.value = false;
    }
    return [];
  }

  void prefillForEdit({
    required int memberId,
    String? fullName,
    String? firstName,
    String? lastName,
    String? phone,
    String? gender,
    String? relationWithUser, // API key: relation_with_user
    String? dob,
    String? areaName,
    String? pinCode,
    String? city,
    String? district,
    String? state,
    String? profileType, // API key: profile_type (name string, not id)
    String? education, // API key: education    (name string, not id)
    String? docName,
    String? ownershipType,
  }) {
    editMemberId = memberId;

    if (fullName != null) fullNameCtrl.text = fullName;
    if (firstName != null) firstNameCtrl.text = firstName;
    if (lastName != null) lastNameCtrl.text = lastName;
    if (phone != null) phoneCtrl.text = phone;
    if (areaName != null) areaNameCtrl.text = areaName;
    if (pinCode != null) pinCodeCtrl.text = pinCode;
    if (city != null) cityCtrl.text = city;
    if (district != null) districtCtrl.text = district;
    if (state != null) stateCtrl.text = state;
    if (docName != null && docName.isNotEmpty) selectedDocName.value = docName;
    if (ownershipType != null && ownershipType.isNotEmpty)
      selectedOwnership.value = ownershipType;

    // ── Gender: API sends "male"/"female" → normalize to "Male"/"Female"/"Other"
    if (gender != null && gender.isNotEmpty) {
      const valid = ['Male', 'Female', 'Other'];
      final norm = gender[0].toUpperCase() + gender.substring(1).toLowerCase();
      selectedGender.value = valid.contains(norm) ? norm : '';
    }

    // ── Relation: API sends "brother" → match by name in dropdown list
    if (relationWithUser != null && relationWithUser.isNotEmpty) {
      DropdownFamilyItem? match;
      for (var e in relationList) {
        if (e.name.toLowerCase() == relationWithUser.toLowerCase()) {
          match = e;
          break;
        }
      }
      if (match != null) {
        selectedRelation.value = match.name;
        selectedRelationId.value = match.id;
      } else {
        // Dropdown not found — set capitalized fallback
        selectedRelation.value = relationWithUser[0].toUpperCase() +
            relationWithUser.substring(1).toLowerCase();
      }
    }

    // ── Profile type: match by id (API returns id string) or by name
    if (profileType != null && profileType.isNotEmpty) {
      DropdownFamilyItem? match;
      final ptInt = int.tryParse(profileType);
      if (ptInt != null) {
        // API returned numeric id — match by id
        for (var e in profileTypes) {
          if (e.id == ptInt) {
            match = e;
            break;
          }
        }
      }
      // Fallback: match by name
      if (match == null) {
        for (var e in profileTypes) {
          if (e.name.toLowerCase() == profileType.toLowerCase()) {
            match = e;
            break;
          }
        }
      }
      if (match != null) {
        selectedProfileType.value = match.name;
        selectedProfileTypeId.value = match.id;
        // Check if it's "Other" — show free-text field
        isOtherProfileType.value = match.name.toLowerCase() == 'other';
      }
    }

    // ── Education: match by id (API returns id string) or by name
    if (education != null && education.isNotEmpty) {
      DropdownFamilyItem? match;
      final edInt = int.tryParse(education);
      if (edInt != null) {
        for (var e in educationList) {
          if (e.id == edInt) {
            match = e;
            break;
          }
        }
      }
      if (match == null) {
        for (var e in educationList) {
          if (e.name.toLowerCase() == education.toLowerCase()) {
            match = e;
            break;
          }
        }
      }
      if (match != null) {
        selectedEducation.value = match.name;
        selectedEducationId.value = match.id;
      }
    }

    // ── DOB: parse "yyyy-MM-dd"
    if (dob != null && dob.isNotEmpty) {
      try {
        final p = dob.split('-');
        if (p.length == 3) {
          selectedDob.value =
              DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
        }
      } catch (_) {}
    }
  }

  // ── Convenience: prefill directly from FamilyListMember ──────────────────
  void prefillFromListMember(FamilyListMember m) {
    existingPhotoUrl.value = m.photo ?? '';
    existingDocFrontUrl.value = m.docFileFront ?? '';
    existingDocBackUrl.value = m.docFileBack ?? '';
    prefillForEdit(
      memberId: m.id,
      fullName: m.fullName ?? m.firstName,
      firstName: m.firstName,
      lastName: m.lastName,
      phone: m.phone,
      gender: m.gender,
      relationWithUser: m.relationWithUser,
      dob: m.dob,
      // areaName and pinCode are correctly mapped from 'address'/'pincode'
      areaName: m.areaName,
      pinCode: m.pinCode,
      city: m.city,
      district: m.district,
      state: m.state,
      profileType: m.profileType,
      education: m.education,
      docName: m.docName,
      ownershipType: m.ownershipType,
    );
  }

  /// Schedule a prefill to run once dropdowns are loaded.
  /// Call this before or during dropdown loading — it will be applied
  /// automatically inside [fetchDropdowns] when lists are ready.
  void schedulePrefill(FamilyListMember member) {
    if (!isLoadingDropdowns.value &&
        profileTypes.isNotEmpty &&
        educationList.isNotEmpty &&
        relationList.isNotEmpty) {
      // Dropdowns already loaded — apply immediately
      prefillFromListMember(member);
    } else {
      // Will be applied once fetchDropdowns finishes
      _pendingPrefill = member;
    }
  }

  // ── Image pickers ────────────────────────────────────────────────────────
  Future<void> pickPhoto({required bool fromCamera}) async {
    final img = await ImagePickerHelper.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 70,
    );
    if (img != null) photoFile.value = img;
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

  // ── DOB helpers ──────────────────────────────────────────────────────────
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

  // ── Validate ─────────────────────────────────────────────────────────────
  bool validate() {
    if (fullNameCtrl.text.trim().isEmpty) {
      ToastMessage.show('Please enter full name'.tr);
      return false;
    }
    if (phoneCtrl.text.trim().isEmpty) {
      ToastMessage.show('Please enter phone number'.tr);
      return false;
    }
    if (phoneCtrl.text.trim().length != 10) {
      ToastMessage.show('Please enter valid 10-digit mobile number'.tr);
      return false;
    }
    if (selectedGender.value.isEmpty) {
      ToastMessage.show('Please select gender'.tr);
      return false;
    }
    if (selectedRelation.value.isEmpty) {
      ToastMessage.show('Please select relation'.tr);
      return false;
    }
    // PinCode is optional — but if entered it must be exactly 6 digits
    final pin = pinCodeCtrl.text.trim();
    if (pin.isNotEmpty && pin.length != 6) {
      ToastMessage.show('Please enter a valid 6-digit pin code'.tr);
      return false;
    }
    // if (selectedProfileType.value.isEmpty) {
    //   ToastMessage.show('Please select profile type'.tr);
    //   return false;
    // }
    // if (selectedEducation.value.isEmpty) {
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
    //   ToastMessage.show('Please enter pincode'.tr);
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
    // if (editMemberId == null) {
    //   if (photoFile.value == null) {
    //     ToastMessage.show('Please upload profile photo'.tr);
    //     return false;
    //   }
    //   if (selectedDocName.value.isEmpty) {
    //     ToastMessage.show('Please select document name'.tr);
    //     return false;
    //   }
    //   if (docFrontFile.value == null) {
    //     ToastMessage.show('Please upload document front'.tr);
    //     return false;
    //   }
    // }
    return true;
  }

  // ── Add — POST /api/family/add  (token in header) ────────────────────────
  // ── Update — POST /api/family/update/{id}  (token in header, all fields) ─
  Future<bool> submitFamilyMember() async {
    try {
      isSubmitting.value = true;
      final token = await _token;
      final d = DioFactory.create();

      final formData = dio_lib.FormData();
      formData.fields.addAll([
        MapEntry('full_name', fullNameCtrl.text.trim()),
        MapEntry('last_name', lastNameCtrl.text.trim()),
        MapEntry('phone', phoneCtrl.text.trim()),
        MapEntry('password', phoneCtrl.text.trim()),
        MapEntry('gender', selectedGender.value.trim().toLowerCase()),
        // API expects relation name (e.g. "sister")
        MapEntry('relation', selectedRelation.value.trim().toLowerCase()),
        MapEntry('area_name', areaNameCtrl.text.trim()),
        MapEntry('pin_code', pinCodeCtrl.text.trim()),
        MapEntry('city', cityCtrl.text.trim()),
        MapEntry('district', districtCtrl.text.trim()),
        MapEntry('state', stateCtrl.text.trim()),
        MapEntry(
            'ownership_type', selectedOwnership.value.trim().toLowerCase()),
        MapEntry('document_name', selectedDocName.value.trim()),
        // API expects profile_type and education as ID (int string)
        // When "Other" is selected, send profile_type_text instead
        MapEntry('profile_type', selectedProfileTypeId.value.toString()),
        if (isOtherProfileType.value &&
            otherProfileTypeCtrl.text.trim().isNotEmpty)
          MapEntry('profile_type_text', otherProfileTypeCtrl.text.trim()),
        MapEntry('education', selectedEducationId.value.toString()),
        MapEntry('dob', dobFormatted),
        MapEntry('trust_id', trustId.toString()),
        // mosque_id dynamic — included for all three family APIs
        if (trustId != 0) MapEntry('mosque_id', trustId.toString()),
      ]);

      print('addSubmit fields: ${formData.fields}');
      print('tojkfhekfe:_____${token}______');

      if (photoFile.value != null) {
        formData.files.add(MapEntry(
            'photo',
            await dio_lib.MultipartFile.fromFile(photoFile.value!.path,
                filename: 'photo.jpg')));
      }
      if (docFrontFile.value != null) {
        formData.files.add(MapEntry(
            'document_file',
            await dio_lib.MultipartFile.fromFile(docFrontFile.value!.path,
                filename: 'doc_front.jpg')));
      }
      if (docBackFile.value != null && selectedDocName.value != 'Pan Card') {
        formData.files.add(MapEntry(
            'document_back_file',
            await dio_lib.MultipartFile.fromFile(docBackFile.value!.path,
                filename: 'doc_back.jpg')));
      }

      final bool isEdit = editMemberId != null;
      final String url = isEdit
          ? '${AppConstants.BASE_URL}/api/family/update/$editMemberId'
          : '${AppConstants.BASE_URL}/api/family/add';

      final resp = await d.post(url, data: formData, options: _authOpts(token));

      print('Submit response: ${resp.data}');
      print('updateghj:_____${formData.fields}______');

      if (resp.statusCode == 200) {
        final msg = resp.data['message']?.toString() ??
            (isEdit ? 'Member updated' : 'Member added');
        ToastMessage.show(msg);
        return resp.data['status'] == true ||
            msg.toLowerCase().contains('success');
      }
      return false;
    } catch (e) {
      print('Submit error: $e');
      ToastMessage.show('Something went wrong'.tr);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  // ── Delete — DELETE /api/family/delete/{id}?mosque_id=X  (token in header) ─
  // mosque_id is REQUIRED by the API — always send it as query param
  Future<bool> deleteFamilyMember(int memberId) async {
    try {
      final token = await _token;
      final resp = await DioFactory.create().delete(
        '${AppConstants.BASE_URL}/api/family/delete/$memberId',
        queryParameters: {'mosque_id': trustId.toString()},
        options: dio_lib.Options(headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        }),
      );
      print('Delete[$memberId] status: ${resp.statusCode} body: ${resp.data}');
      final dynamic data = resp.data;
      final String msg = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : '';
      return resp.statusCode == 200 &&
          ((data is Map && data['status'] == true) ||
              msg.toLowerCase().contains('removed') ||
              msg.toLowerCase().contains('success'));
    } catch (e) {
      print('Delete error: $e');
      return false;
    }
  }
}

// ── Dropdown model ────────────────────────────────────────────────────────────
class DropdownFamilyItem {
  final int id;
  final String name;
  DropdownFamilyItem({required this.id, required this.name});
}

// ── FamilyListMember — exact mapping of /api/family/list response fields ──────
//
// API response fields (confirmed):
//   id, first_name, last_name, full_name, phone, city, gender,
//   relation_with_user, profile_type, education, dob, pin_code,
//   ownership_type, document_name, document_file, area_name,
//   landmark, district, state, pro_pic, trust_member_no, fee_type
// ─────────────────────────────────────────────────────────────────────────────
class FamilyListMember {
  final int id;
  final String? firstName;
  final String? lastName;
  final String? fullName;
  final String? phone;
  final String? gender;
  final String? relationWithUser;
  final String? dob;
  final String? photo;
  final String? areaName;
  final String? pinCode;
  final String? city;
  final String? district;
  final String? state;
  final String? profileType;
  final String? education;
  final String? docName;
  final String? ownershipType;
  final String? trustMemberNo;
  final String? feeType;
  // document_file from API — may be a single URL string or JSON list
  final String? docFileFront;
  final String? docFileBack;

  FamilyListMember({
    required this.id,
    this.firstName,
    this.lastName,
    this.fullName,
    this.phone,
    this.gender,
    this.relationWithUser,
    this.dob,
    this.photo,
    this.areaName,
    this.pinCode,
    this.city,
    this.district,
    this.state,
    this.profileType,
    this.education,
    this.docName,
    this.ownershipType,
    this.trustMemberNo,
    this.feeType,
    this.docFileFront,
    this.docFileBack,
  });

  factory FamilyListMember.fromJson(Map<String, dynamic> j) {
    // Build full photo URL
    String? rawPhoto = j['pro_pic'];
    String? photoUrl;
    if (rawPhoto != null && rawPhoto.isNotEmpty) {
      photoUrl = rawPhoto.startsWith('http')
          ? rawPhoto
          : '${AppConstants.BASE_URL}/$rawPhoto';
    }

    // Parse document_file — can be null, string, or List
    String? docFront;
    String? docBack;
    final rawDoc = j['document_file'];
    if (rawDoc != null) {
      List<String> urls = [];
      if (rawDoc is List) {
        urls = rawDoc
            .map((e) {
              final s = e.toString();
              return s.startsWith('http') ? s : '${AppConstants.BASE_URL}/$s';
            })
            .where((s) => s.isNotEmpty)
            .toList();
      } else if (rawDoc is String && rawDoc.isNotEmpty) {
        final s = rawDoc.startsWith('http')
            ? rawDoc
            : '${AppConstants.BASE_URL}/$rawDoc';
        urls = [s];
      }
      if (urls.isNotEmpty) docFront = urls[0];
      if (urls.length > 1) docBack = urls[1];
    }

    return FamilyListMember(
      id: j['id'] ?? 0,
      firstName: j['first_name'],
      lastName: j['last_name'],
      fullName: j['full_name'],
      phone: j['phone'],
      gender: j['gender'],
      relationWithUser: j['relation_with_user'],
      dob: j['dob'],
      photo: photoUrl,
      // API returns 'address' (not 'area_name') and 'pincode' (not 'pin_code')
      areaName: j['address'] ?? j['area_name'],
      pinCode: j['pincode'] ?? j['pin_code'],
      city: j['city'],
      district: j['district'],
      state: j['state'],
      // API may return profile_type / education as id string or name
      profileType: j['profile_type']?.toString(),
      education: j['education']?.toString(),
      docName: j['document_name'],
      ownershipType: j['ownership_type'],
      trustMemberNo: j['trust_member_no'],
      feeType: j['fee_type'],
      docFileFront: docFront,
      docFileBack: docBack,
    );
  }
}
