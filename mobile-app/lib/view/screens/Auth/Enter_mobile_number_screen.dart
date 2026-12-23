import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../controller/login_controller.dart';
import '../../../theme/app_color.dart';
import '../../../util/dimensions.dart';
import '../../../util/images.dart';
import '../../../util/styles.dart';
import '../../../widgets/ToastMessages.dart';

class EnterMobileNumberScreen extends StatefulWidget {
  const EnterMobileNumberScreen({super.key});

  @override
  State<EnterMobileNumberScreen> createState() =>
      _EnterMobileNumberScreenState();
}

class _EnterMobileNumberScreenState extends State<EnterMobileNumberScreen> {
  final TextEditingController _phoneController = TextEditingController();
  String countryCode = "+91";
  final LoginController _loginController = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    // compute responsive background height so it stays fixed at the bottom across devices
    final double screenHeight = MediaQuery.of(context).size.height;
    // Use around 30% of screen height but clamp to reasonable bounds
    double bgHeight = (screenHeight * 0.32).clamp(160.0, 360.0).toDouble();
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      resizeToAvoidBottomInset:
          false, // Background image ko keyboard se push hone se rokne ke liye
      body: Stack(
        children: [
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Opacity(
              opacity: 0.4,
              child: Image.asset(
                Images.Background_image,
                fit: BoxFit.fitWidth,
                alignment: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              // add bottom padding equal to background height so content never overlaps
              padding: EdgeInsets.fromLTRB(
                Dimensions.PADDING_SIZE_DEFAULT,
                0,
                Dimensions.PADDING_SIZE_DEFAULT,
                bgHeight + 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 50),

                  // Logo Section (Centered)
                  Center(
                    child: Image.asset(
                      Images.App_Logo,
                      width: MediaQuery.of(context).size.width * 0.7,
                      height: screenHeight * 0.20,
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 60),

                  // Title & Subtitle (Arabic Bismillah for all languages)
                  SizedBox(
                    width: double.infinity,
                    child: Text(
                      'begin_your_journey'.tr,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.getFont(
                        'Scheherazade New',
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: Text(
                      'stay_connected_subtitle'.tr,
                      textAlign: TextAlign.center,
                      style: robotoRegular.copyWith(
                        color: Colors.grey,
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      ),
                    ),
                  ),

                  SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: const Color.fromRGBO(0, 0, 0, 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        Text(
                          countryCode,
                          style: robotoMedium.copyWith(fontSize: 18),
                        ),
                        SizedBox(width: 15),
                        Expanded(
                          child: TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.number,
                            // enforce digits only and length limit to prevent spaces/special chars
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            maxLength: 10,
                            maxLengthEnforcement: MaxLengthEnforcement.enforced,
                            style: robotoMedium.copyWith(fontSize: 18),
                            decoration: InputDecoration(
                              counterText: "",
                              border: InputBorder.none,
                              hintText: "Enter your mobile number".tr,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Get OTP Button
                  Obx(() => _loginController.isLoading.value
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: AppColor.primary))
                      : SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: () {
                              String mobile = _phoneController.text.trim();
                              if (mobile.length < 10) {
                                ToastMessage.show(
                                    "Please enter a 10 Digit number");
                                return;
                              }
                              _loginController.sendOtp(mobile: mobile);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.secondary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            child: Text(
                              'get_otp'.tr,
                              style: robotoBold.copyWith(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
