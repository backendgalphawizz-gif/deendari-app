import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:deenverse/helper/fcm_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../helper/auth_service.dart';
import '../helper/image_picker_helper.dart';
import '../helper/route_helper.dart';
import '../util/api_services.dart';
import '../util/app_constants.dart';
import '../util/shard_prefrences.dart';
import '../widgets/ToastMessages.dart';

class EditProfileController extends GetxController {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController refferalController = TextEditingController();
  final TextEditingController firstnameController = TextEditingController();
  final TextEditingController fullnameController = TextEditingController();
  final TextEditingController lastnameController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController mobileNumberController = TextEditingController();

  RxString selectedGender = 'Male'.obs;
  Rx<XFile?> profileImage = Rx<XFile?>(null);
  RxBool isLoading = false.obs;
  RxString profileImageUrl = ''.obs;
  RxString userCity = ''.obs;

  Future<void> pickImage({required bool fromCamera}) async {
    final image = await ImagePickerHelper.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
    );
    if (image != null) {
      profileImage.value = image;
    }
  }

  Future<void> updateProfile({File? imageFile}) async {
    isLoading.value = true;
    print("kasjkajksajk $imageFile");
    try {
      String token = await SharedPre.getStringValue(SharedPre.userToken);
      var uri = Uri.parse('${AppConstants.BASE_URL}/api/signup');

      var request = http.MultipartRequest('POST', uri);
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      // request.fields['first_name'] = firstnameController.text.trim();
      request.fields['full_name'] = fullnameController.text.trim();
      request.fields['last_name'] = lastnameController.text.trim();
      request.fields['gender'] = selectedGender.value;
      request.fields['city'] = cityController.text.trim();
      request.fields['email'] = emailController.text.trim();
      request.fields['referral_code'] = refferalController.text.trim();

      if (imageFile != null) {
        print(imageFile);
        request.files
            .add(await http.MultipartFile.fromPath('pro_pic', imageFile.path));
      }

      print("dgvbczxczxczxzxc  ${request.fields}");
      print("update profile image ${imageFile?.path}");
      var response = await request.send();
      print("Update Response: ${response.statusCode}");
      if (response.statusCode == 401 || response.statusCode == 403) {
        AuthService.handleUnauthorized();
        isLoading.value = false;
        return;
      }
      var responseBody = await response.stream.bytesToString();
      final decodedResponse = json.decode(responseBody);

      print("Update Response: ${response.statusCode}");

      if (decodedResponse["status"] == true) {
        ToastMessage.show(decodedResponse["message"]);
        print("asdadlasdka ${decodedResponse["message"]}");
        SharedPre.setValue(SharedPre.userData, decodedResponse["user"]);
        await getProfile();
        Get.back();
      } else {
        ToastMessage.show(decodedResponse["message"] ?? "Update failed");
      }
    } catch (e) {
      ToastMessage.show("Failed to update profile");
      print("Error updating: $e");
    }
    isLoading.value = false;
  }

  Future<void> updateProfile1({File? imageFile}) async {
    isLoading.value = true;
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
    try {
      String token = await SharedPre.getStringValue(SharedPre.userToken);
      var uri = Uri.parse('${AppConstants.BASE_URL}/api/signup');

      var request = http.MultipartRequest('POST', uri);
      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });
      print('signuptoken:_____${token}______');
      String? fcmToken = await FcmHelper.getToken();
      // request.fields['first_name'] = firstnameController.text.trim();
      request.fields['full_name'] = fullnameController.text.trim();
      request.fields['last_name'] = lastnameController.text.trim();
      request.fields['gender'] = selectedGender.value;
      request.fields['city'] = cityController.text.trim();
      request.fields['email'] = emailController.text.trim();
      request.fields['referred_by'] = refferalController.text.trim();
      request.fields['fcm_id'] = fcmToken.toString();
      request.fields['device_id'] = androidInfo.id.toString();

      if (imageFile != null) {
        print("objectdgfdg");
        print(imageFile);
        request.files.add(
          await http.MultipartFile.fromPath('pro_pic', imageFile.path),
        );
      }

      print("sign up para ${request.fields}");
      print(imageFile?.path);
      var response = await request.send();
      print("Update Response: ${response.statusCode}");
      if (response.statusCode == 401 || response.statusCode == 403) {
        AuthService.handleUnauthorized();
        isLoading.value = false;
        return;
      }
      var responseBody = await response.stream.bytesToString();
      final decodedResponse = json.decode(responseBody);

      print("Update Response: ${response.statusCode}");

      if (decodedResponse["status"] == true) {
        ToastMessage.show(decodedResponse["message"]);
        Get.offAllNamed(RouteHelper.bottomNavbar);
        SharedPre.setValue(SharedPre.userData, decodedResponse["user"]);
        await getProfile();
        Get.back();
      } else {
        ToastMessage.show(decodedResponse["message"] ?? "Update failed");
      }
    } catch (e) {
      ToastMessage.show("Full Name feild is required");
      print("Error updating: $e");
    }

    isLoading.value = false;
  }

  RxString referralCode = ''.obs;
  var fullName = ''.obs;

  Future<void> getProfile() async {
    print("zgdfgfvxcvxcvxvcb");
    try {
      isLoading.value = true;
      // Get token from shared preferences
      String token = await SharedPre.getStringValue(SharedPre.userToken);

      // Call the API
      var response = await apiBaseHelper.getAPICall(
        Uri.parse('${AppConstants.BASE_URL}/api/getProfile'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print("getProfile response: $response");

      if (response["user"] != null) {
        final userData = response["user"];
        print("asadawerwre ${userData}");

        // Fix: populate fullnameController from API full_name OR fallback to first+last
        if (userData["full_name"] != null &&
            userData["full_name"].toString().isNotEmpty) {
          fullnameController.text = userData["full_name"];
        } else {
          fullnameController.text =
              '${userData["first_name"] ?? ''} ${userData["last_name"] ?? ''}'
                  .trim();
        }

        lastnameController.text = userData["last_name"] ?? '';
        cityController.text = userData["city"] ?? '';
        userCity.value = userData["city"] ?? '';
        emailController.text = userData["email"] ?? '';
        mobileNumberController.text =
            userData["mobile"] ?? userData["phone"] ?? '';
        profileImageUrl.value = (userData['pro_pic'] ?? '').toString();

        String gender = userData["gender"]?.toString().toLowerCase() ?? 'male';
        switch (gender) {
          case 'male':
            selectedGender.value = 'Male';
            break;
          case 'female':
            selectedGender.value = 'Female';
            break;
          default:
            selectedGender.value = 'Other';
        }

        await SharedPre.setValue(SharedPre.userData, userData);
        referralCode.value = userData["referral_code"] ?? "";

        // Fix: prioritize full_name if available, else combine first and last
        if (userData["full_name"] != null &&
            userData["full_name"].toString().isNotEmpty) {
          fullName.value = userData["full_name"];
        } else {
          fullName.value =
              '${userData["first_name"] ?? ''} ${userData["last_name"] ?? ''}'
                  .trim();
        }

        userCity.value = userData["city"] ?? '';

        update(); // Refresh UI
      } else {
        ToastMessage.show(response["message"] ?? "Failed to fetch profile");
        print("API Error: ${response["message"]}");
      }
    } catch (e) {
      ToastMessage.show("Something went wrong while fetching profile");
      print("getProfile error: $e");
    } finally {
      isLoading.value = false;
    }
  }
  //
  // @override
  // void onClose() {
  //   // Dispose controllers when the controller is destroyed
  //   emailController.dispose();
  //   firstnameController.dispose();
  //   lastnameController.dispose();
  //   cityController.dispose();
  //   super.onClose();
  // }
}
