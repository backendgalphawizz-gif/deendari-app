import 'dart:async';

import 'package:deenverse/helper/route_helper.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../util/ApiString.dart';
import '../widgets/ToastMessages.dart';
import 'appBase_controller.dart';

class LoginController extends AppBaseController {
  bool isHidden = true;

  var phone = '';

  String login = 'Email';
  int num = 0;

  RxBool isLoading = false.obs;

  // User? userData;

  @override
  Future<void> onInit() async {
    // TODO: implement onInit
    super.onInit();
    // TODO: implement initState
  }

  void togglePaaswordView() {
    isHidden = !isHidden;
  }

  void updateLoginType(String value) {
    if (value == 'Email') {
      num = 0;
    } else {
      num = 1;
    }
    login = value;
    update();
  }

  final formKey = GlobalKey<FormState>();

  Future<void> sendOtp({required String mobile}) async {
    isLoading.value = true;

    var param = {'phone': mobile};
    try {
      final getData = await apiBaseHelper.postAPICall(getUserLogin, param);
      final msg = getData['message']?.toString() ?? 'Something went wrong';
      ToastMessage.show(msg);

      if (getData['errors'] != null) {
        return;
      }

      final arguments = <String, dynamic>{'phone': mobile};
      if (getData['otp'] != null) {
        arguments['otp'] = getData['otp'];
      }
      Get.toNamed(RouteHelper.verify, arguments: arguments);
    } catch (e) {
      ToastMessage.show('Failed to send OTP');
    } finally {
      isLoading.value = false;
    }
  }
}
