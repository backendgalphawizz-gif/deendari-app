import 'dart:async';
import 'package:deenverse/helper/route_helper.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../util/ApiString.dart';
import '../../util/api_services.dart';
import '../../widgets/ToastMessages.dart';
import '../appBase_controller.dart';

class SignInController extends AppBaseController {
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

    try {
      var param = {'mobile': mobile};
      var getData = await apiBaseHelper.postAPICall(getUserLogin, param);

      dynamic? otp = getData['data'][0]['otp'];
      String msg = getData['message'];
      ToastMessage.show(msg);
      if (otp != null) {
        Get.toNamed(
          RouteHelper.verify,
          arguments: [mobile, otp, 'signup'],
        );
      }
    } catch (e) {
      ToastMessage.show("Something went wrong. Please try again.");
    } finally {
      isLoading.value = false;
    }
  }
}