import 'package:deenverse/helper/route_helper.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:deenverse/helper/fcm_helper.dart';
import 'package:get/get.dart';

import '../util/ApiString.dart';
import '../util/api_services.dart';
import '../util/shard_prefrences.dart';
import '../widgets/ToastMessages.dart';
import 'appBase_controller.dart';

class OTPVerifyController extends AppBaseController {
  var mobile, comFrom;
  @override
  late Map<String, dynamic> data;

  @override
  void onInit() {
    super.onInit();
    data = Get.arguments as Map<String, dynamic>;

    otp = data['otp']?.toString() ?? '';
    mobile = data['phone'].toString();
    comFrom = data['comFrom']?.toString() ?? '';
  }

  RxBool isLoading = false.obs;
  // List data = [];
  var otp;
  var textotp;

  Future<void> resendOtp({required String mobile}) async {
    isLoading.value = true;

    var param = {
      'mobile': mobile,
    };
    print('hjf:_____${param}______');
    apiBaseHelper.postAPICall(getUserLogin, param).then((getData) {
      dynamic? error = getData['data'][0]['otp'];
      if (error != null) {
        String msg = getData['message'];
        ToastMessage.show(msg);
        otp = getData['data'][0]['otp'];
        update();
      } else {
        String msg = getData['message'];
        ToastMessage.show(msg);
      }
      isLoading.value = false;
    });
  }

  /* Future<void> verifyOTP({String? otp, dynamic mobile}) async {
    isLoading.value = true;

    var param = {
      'phone': mobile,
      'otp': otp,
    };

    apiBaseHelper.postAPICall(verfyOtp, param).then((getData) async {
      final error = getData['errors'];
      print('asfaffggf$error');

      if (error == null) {
        String msg = getData['message']?.toString() ?? 'Login successful';

        final token = getData['token'];
        if (token != null && token is String) {
          await SharedPre.setValue(SharedPre.userToken, token);
          print("token saved: $token");
          log("${token}");
        } else {
          print("Token is missing or invalid");
        }

        final user = getData['user'];
        if (user != null) {
          await SharedPre.setValue('userId', user['id'].toString());
          await SharedPre.setValue('userPhone', user['phone'].toString());
        }

        await SharedPre.setValue(SharedPre.isLogin, true);
        ToastMessage.show(msg);
        Get.offAllNamed(RouteHelper.bottomNavbar);
      } else {
        String msg = error[0]['message']?.toString() ?? 'OTP verification failed';
        ToastMessage.show(msg);
      }

      isLoading.value = false;
    }).catchError((e) {
      isLoading.value = false;
      ToastMessage.show('An error occurred while verifying OTP');
      print("verifyOTP error: $e");
    });
  }*/

  Future<void> verifyOTP({String? otp, dynamic mobile}) async {
    isLoading.value = true;
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    String? token = await FcmHelper.getToken();
    var param = {
      'phone': mobile,
      'otp': otp,
      'fcm_id': token.toString(),
      "device_id": androidInfo.id,
    };
    print("verifyfyfyf otpp $param");
    apiBaseHelper.postAPICall(verfyOtp, param).then((getData) async {
      final error = getData['errors'];
      print('Response Errors: $error all datat $getData');

      if (error == null) {
        String msg = getData['message']?.toString().toLowerCase() ?? '';

        final token = getData['token'];
        final userId = getData['user']['id'];
        print("user id isss $userId");
        if (token != null && token is String) {
          await SharedPre.setValue(SharedPre.userToken, token);
          print("Token saved: $token");
        } else {
          print("Token is missing or invalid");
        }
        if (userId != null) {
          await SharedPre.setValue(SharedPre.userId, userId.toString());
        }
        print("gfdgdffdgdgdgdgdfgdgdfgdgd $msg");
        final user = getData['user'];
        print("dfgdddddddddddddd $user");
        if (user != null) {
          if (user['id'] != null) {
            await SharedPre.setValue('userId', user['id'].toString());
          }
          await SharedPre.setValue('userPhone', user['phone'].toString());
        }

        if (user != null) {
          await SharedPre.setValue('userId', user['id'].toString());
          await SharedPre.setValue('userPhone', user['phone'].toString());
        }

        await SharedPre.setValue(SharedPre.isLogin, true);
        ToastMessage.show(msg);
        // Conditional Navigation based on message

        if (msg.contains("otp verified successfully")) {
          // If registered successfully, go to Register screen to collect more info
          Get.offAllNamed(RouteHelper.register, arguments: {'phone': mobile});
        } else if (msg.contains("login successful")) {
          // If already registered, go to Dashboard
          // Get.offAllNamed(RouteHelper.register);
          Get.offAllNamed(RouteHelper.bottomNavbar);
        } else {
          // Fallback (default to Dashboard)
          // Get.offAllNamed(RouteHelper.bottomNavbar);
        }
      } else {
        String msg =
            error[0]['message']?.toString() ?? 'OTP verification failed';
        ToastMessage.show(msg);
      }

      isLoading.value = false;
    }).catchError((e) {
      isLoading.value = false;
      ToastMessage.show('Wrong Otp');
      print("verifyOTP error: $e");
    });
  }
}
