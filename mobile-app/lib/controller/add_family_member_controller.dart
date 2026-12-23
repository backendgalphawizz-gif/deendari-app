// controller/add_family_member_controller.dart
import 'dart:io';
import 'package:deenverse/data/model/sub_user_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../util/api_services.dart';
import '../util/app_constants.dart';
import '../util/shard_prefrences.dart';
import '../widgets/ToastMessages.dart';

class FamilyMember extends GetxController {
  final ApiBaseHelper _apiBaseHelper = ApiBaseHelper();

  var isLoading = false.obs;

  Future<void> submitProfile({
    required String fname,
    required String lname,
    required String phone,
    required String email,
    required String city,
    required String gender,
    required dynamic relation,
    required File? image,
  }) async {
    try {
      isLoading.value = true;

      Map<String, String> body = {
        'first_name': fname,
        'last_name': lname,
        'email': email,
        'phone': phone,
        'gender': gender.toLowerCase(),
        'city': city,
        'langauage': 'english',
        'relation_with_user': relation
      };

      var response = await _apiBaseHelper.multipartRequest(
        Uri.parse('${AppConstants.BASE_URL}/api/addSubUser'),
        body,
        imageFile: image,
        imageFieldName: 'pro_pic',
      );
      print(response);
      if (response != null && response['status'] == true) {
        ToastMessage.show(response['message'] ?? 'User added');
        isLoading.value = false;
        Get.back();
      } else {
        ToastMessage.show(response?['message'] ?? 'Failed to add');
      }
    } catch (e) {
      ToastMessage.show("Error: $e");
    } finally {
      isLoading.value = false;
    }
  }
  @override
  void onInit() {
    super.onInit();
    fetchSubUsers();
  }
  var subUserList = <SubUserModel>[].obs;

  Future<void> fetchSubUsers() async {
    try {
      isLoading.value = true;
      final token = await SharedPre.getStringValue(SharedPre.userToken);
      final response = await ApiBaseHelper().getAPICall(
        Uri.parse("${AppConstants.BASE_URL}/api/listSubUser"),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
print(response["data"]);
print("mmmmmmmmmmm");
      if (response["status"] == true && response["data"] != null) {
        subUserList.value = List.from(response["data"]).map((e) => SubUserModel.fromJson(e)).toList();
      } else {
        subUserList.clear();
      }
    } catch (e) {
      subUserList.clear();
    } finally {
      isLoading.value = false;
    }
  }
}
