import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sms_autofill/sms_autofill.dart';

import '../../../controller/login_controller.dart';
import '../../../controller/otp_controller.dart';
import '../../../theme/app_color.dart';
import '../../../util/ApiString.dart';
import '../../../util/api_services.dart';
import '../../../util/images.dart';
import '../../../widgets/ToastMessages.dart';

class VerifyOtp extends StatefulWidget {
  VerifyOtp({super.key});

  @override
  State<VerifyOtp> createState() => _VerifyOtpState();
}

class _VerifyOtpState extends State<VerifyOtp> with CodeAutoFill {
  final OTPVerifyController controller = Get.put(OTPVerifyController());
  late String phone;
  int? serverOtp;
  final LoginController _loginController = Get.put(LoginController());

  final TextEditingController pinController = TextEditingController();

  int _secondsRemaining = 60;
  bool _canResend = false;
  Timer? _timer;

  void _startTimer() {
    _secondsRemaining = 60;
    _canResend = false;

    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        timer.cancel();
        setState(() {
          _canResend = true;
        });
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  Future<void> resendOtp(BuildContext context, String mobile) async {
    if (!_canResend) return;

    _loginController.isLoading.value = true;

    var param = {'phone': mobile};

    apiBaseHelper.postAPICall(getUserLogin, param).then((getData) {
      String msg = getData['message'] ?? 'Something went wrong';

      ToastMessage.show(msg);

      if (getData['errors'] == null) {
        setState(() {
          if (getData['otp'] != null) {
            serverOtp = int.tryParse(getData['otp'].toString());
          }
        });

        pinController.clear();
        controller.textotp = "";
        controller.otp = "";
        _startTimer();
      }

      _loginController.isLoading.value = false;
    }).catchError((e) {
      _loginController.isLoading.value = false;
      ToastMessage.show('Failed to resend OTP');
    });
  }

  @override
  void initState() {
    super.initState();

    listenForCode();

    final args = Get.arguments as Map<String, dynamic>;
    phone = args['phone'].toString();
    if (args['otp'] != null) {
      serverOtp = int.tryParse(args['otp'].toString());
    }

    // Clear any lingering OTP state in controller to prevent stale values
    controller.otp = "";
    controller.textotp = "";

    // Rebuild when user types so the submit button enables/disables correctly
    pinController.addListener(() {
      if (mounted) setState(() {});
    });

    _startTimer();
    _checkAndSubmitSavedOtp();
  }

  @override
  void codeUpdated() {
    if (code != null) {
      // fill UI and controller state when SMS autofill provides the code
      pinController.text = code!;
      controller.otp = code!; // ensure controller has the value
      controller.textotp = code!;
    }
  }

  void _checkAndSubmitSavedOtp() async {
    String signature = await SmsAutoFill().getAppSignature;
    print('_Signature____${signature}');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedOtp = prefs.getString('entered otp');
    String? savedPhone = prefs.getString('otp phone');

    if (savedOtp != null && savedPhone == phone) {
      // Only auto-submit if the saved OTP matches the latest OTP we have (server-provided)
      pinController.text = savedOtp; // fill UI
      controller.textotp = savedOtp;
      controller.otp = savedOtp;

      if (serverOtp == null || savedOtp == serverOtp.toString()) {
        controller.verifyOTP(otp: savedOtp, mobile: phone);
      } else {
        ToastMessage.show('Please use the latest OTP sent to your phone'.tr);
      }

      await prefs.remove('entered otp');
      await prefs.remove('otp phone');
    }
  }

  @override
  void dispose() {
    cancel();
    pinController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Pin Theme for grey boxes (matching your image)
    final defaultPinTheme = PinTheme(
      width: 65,
      height: 70,
      textStyle: const TextStyle(
          fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0), // Light grey background
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.transparent),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      // resizeToAvoidBottomInset true rakha hai taaki keyboard aane par image ke upar na chadhe
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // --- 1. FIXED BACKGROUND IMAGE AT BOTTOM ---
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Opacity(
              opacity:
                  0.5, // Image ko thoda light rakha hai text ki readability ke liye
              child: Image.asset(
                Images.Background_image,
                fit: BoxFit.fitWidth,
                alignment: Alignment.bottomCenter,
              ),
            ),
          ),

          // --- 2. SCROLLABLE CONTENT ---
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start, // Left alignment for text
                children: [
                  const SizedBox(height: 50),

                  // Logo (Centered)
                  Center(
                    child: Image.asset(
                      Images.App_Logo,
                      width: MediaQuery.of(context).size.width * 0.7,
                      height: 160,
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Verification Title
                  Text(
                    'Verification'.tr,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Subtitle
                  Text(
                    'Enter code for verification'.tr,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Center(
                    child: Pinput(
                      controller: pinController,
                      length: 4,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: defaultPinTheme.copyWith(
                        decoration: defaultPinTheme.decoration!.copyWith(
                          border: Border.all(
                              color: const Color(0xFF1B5E20), width: 1),
                        ),
                      ),
                      onChanged: (value) => controller.otp = value,
                    ),
                  ),
                  const SizedBox(height: 35),
                  Obx(() {
                    if (controller.isLoading.value) {
                      return Center(
                          child: CircularProgressIndicator(
                              color: AppColor.primary));
                    }

                    final entered = pinController.text.trim();

                    return SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          // Validation: empty -> show message; <4 -> show message
                          if (entered.isEmpty) {
                            ToastMessage.show('Please enter 4-digit OTP');
                            return;
                          }
                          if (entered.length < 4) {
                            ToastMessage.show('Please enter 4-digit OTP');
                            return;
                          }

                          if (serverOtp != null &&
                              entered != serverOtp.toString()) {
                            ToastMessage.show('Wrong OTP'.tr);
                            return;
                          }

                          controller.verifyOTP(otp: entered, mobile: phone);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color(0xFF1B5E20), // Dark green theme
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Submit'.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 25),
                  Center(
                    child: _canResend
                        ? InkWell(
                            onTap: () => resendOtp(context, phone),
                            child: Text(
                              'Resend'.tr,
                              style: const TextStyle(
                                color: Color(0xFF1B5E20),
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          )
                        : Text(
                            '${'Resend in'.tr} $_secondsRemaining s',
                            style: const TextStyle(color: Colors.grey),
                          ),
                  ),
                  const SizedBox(height: 250),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BackgroundContainer extends StatelessWidget {
  final Widget child;

  const BackgroundContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          SizedBox(
            height: 60,
          ),
          // Full-height background image
          Positioned.fill(
            child: Image.asset(
              "assets/icon/background.png",
              fit: BoxFit.cover,
            ),
          ),
          // Foreground scrollable content
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: screenHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // const SizedBox(height: 30),
                      Image.asset(
                        "assets/icon/deendari_logo.png",
                        width: MediaQuery.of(context).size.width * 0.7,
                        height: screenHeight * 0.20,
                        fit: BoxFit.contain,
                      ),
                      // const SizedBox(height: 20),
                      child,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
