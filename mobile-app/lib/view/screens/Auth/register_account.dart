import 'package:deenverse/helper/route_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../controller/edit_profile_controller.dart';
import '../../../theme/app_color.dart';
import '../../primartbutton/primary_button.dart';
import 'otp_screen.dart';

class Register extends StatelessWidget {
  Register({super.key});

  // Select options for married field
  final marrieditems = [
    DropdownMenuItem(
        value: "single",
        child: Text(
          "Single",
        )),
    DropdownMenuItem(
        value: "married",
        child: Text(
          "Married",
        )),
  ];
  final TextEditingController FirstnameController = TextEditingController();
  final TextEditingController LAstnameController = TextEditingController();
  final TextEditingController ReffralnameController = TextEditingController();
  final EditProfileController controller = Get.put(EditProfileController());

  final genderItems = [
    DropdownMenuItem(
        value: "male",
        child: Text(
          "Male",
        )),
    DropdownMenuItem(
        value: "female",
        child: Text(
          "Female",
        )),
  ];

  @override
  Widget build(BuildContext context) {
    // Get phone number from route arguments
    final args = Get.arguments;
    final String phoneNumber =
        (args != null && args is Map && args['phone'] != null)
            ? args['phone'].toString()
            : '';

    return Scaffold(
        resizeToAvoidBottomInset: true,
        body: BackgroundContainer(
          child: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "Sign Up".tr,
                        style: TextStyle(
                          color: AppColor.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Column(
                        children: [
                          DefaultInput(
                              label: "",
                              Controller: controller.fullnameController,
                              hintText: "Full Name".tr,
                              maxLength: 20,
                              keyboardType: TextInputType.text,
                              // inputFormatters: [
                              //   FilteringTextInputFormatter.allow(
                              //       RegExp(r'[a-zA-Z\s]'))
                              // ],
                              icon: Icons.person_outline_rounded),
                          // Read-only mobile number field (auto-filled from OTP verification)
                          const SizedBox(height: 20),
                          TextFormField(
                            initialValue: phoneNumber,
                            readOnly: true,
                            enabled: false,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              fillColor: Colors.grey.shade200,
                              filled: true,
                              counter: const Offstage(),
                              prefixIcon: Icon(
                                Icons.phone_outlined,
                                color: AppColor.grey2,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: AppColor.border),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: AppColor.border),
                              ),
                              hintText: "Mobile Number".tr,
                            ),
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          // DefaultInput(
                          //     label: "",
                          //     Controller: controller.lastnameController,
                          //     hintText: "Last Name",
                          //     maxLength: 20,
                          //     keyboardType: TextInputType.text,
                          //     inputFormatters: [
                          //       FilteringTextInputFormatter.allow(
                          //           RegExp(r'[a-zA-Z\s]'))
                          //     ],
                          //     icon: Icons.person_outline_rounded),
                          // DefaultInput(
                          //   label: "",
                          //   Controller: controller.refferalController,
                          //   hintText: "Referral Code.",
                          //   maxLength: 20,
                          //   keyboardType: TextInputType.text,
                          //   inputFormatters: [
                          //     FilteringTextInputFormatter.allow(
                          //       RegExp(r'[a-zA-Z0-9]'),
                          //     ),
                          //   ],
                          //   icon: Icons.password,
                          // ),

                          /*          DefaultDropdownInput(
                            label: "",
                            hintText: "Gender",
                            icon: Icons.male_rounded,
                            items: genderItems,
                            value: "male",
                            onChanged: (value) {},
                          ),
                          DefaultInput(
                              label: "",
                              hintText: "city",
                              maxLength: 20,
                              keyboardType: TextInputType.text,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[a-zA-Z\s]'))
                              ],
                              icon: Icons.person_outline_rounded),*/

                          // const SizedBox(height: 40),
                          // Text(
                          //   "Trouble signing in?",
                          //   style: TextStyle(fontSize: 18),
                          // ),
                          const SizedBox(height: 30),
                          Obx(() => PrimaryBtn(
                                title: "Sign Up".tr,
                                onPressed: () {
                                  controller.updateProfile1();
                                },
                                isLoading: controller.isLoading.value,
                              )),
                          /*PrimaryBtn(
                            title: "SingUp",
                            onPressed: ()  {Get.toNamed(RouteHelper.bottomNavbar);
                            },
                          ),*/
                          const SizedBox(height: 20),
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(RouteHelper.mobilenumber);
                            },
                            child: Text.rich(
                              TextSpan(
                                text: "Already have an account?".tr,
                                style: TextStyle(
                                    fontSize: 18, color: Colors.black),
                                children: [
                                  TextSpan(
                                    text: "Log in".tr,
                                    style: TextStyle(
                                      color: AppColor.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ]),
              ),
            ),
          ),
        ));
  }
}

class DefaultInput extends StatefulWidget {
  final String label;
  final String hintText;
  final IconData icon;
  final int? maxLength;
  final dynamic Controller;
  final List<TextInputFormatter>? inputFormatters;
  final bool password;
  final bool showIcon;
  final TextInputType keyboardType;

  const DefaultInput({
    Key? key,
    required this.label,
    required this.hintText,
    required this.Controller,
    this.icon = Icons.abc,
    this.inputFormatters,
    this.maxLength,
    this.password = false,
    this.showIcon = true,
    this.keyboardType = TextInputType.text,
  }) : super(key: key);

  @override
  State<DefaultInput> createState() => _DefaultInputState();
}

class _DefaultInputState extends State<DefaultInput> {
  bool hide = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(widget.label, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 20),
        TextFormField(
          controller: widget.Controller,
          // style: Theme.of(context).textTheme.headlineLarge,
          maxLength: widget.maxLength,
          obscureText: widget.password ? hide : false,
          inputFormatters: widget.inputFormatters,
          keyboardType: widget.keyboardType,
          decoration: InputDecoration(
            fillColor: Colors.white,
            filled: true,
            counter: const Offstage(),
            prefixIcon: widget.showIcon
                ? Icon(
                    widget.icon,
                    color: AppColor.grey2,
                  )
                : null,
            suffixIcon: widget.password
                ? IconButton(
                    onPressed: () {
                      setState(() {
                        hide = !hide;
                      });
                    },
                    icon: Icon(
                      hide ? Icons.visibility_off : Icons.visibility,
                      color: AppColor.grey,
                    ),
                  )
                : null,
            border: OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColor.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColor.primary),
            ),
            hintText: widget.hintText,
            // hintStyle: Theme.of(context)
            //     .textTheme
            //     .headlineSmall
            //     ?.copyWith(color: AppColor.grey),
          ),
        ),
      ],
    );
  }
}

class DefaultDropdownInput<T> extends StatelessWidget {
  final String label;
  final String hintText;
  final IconData icon;
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final ValueChanged<T?> onChanged;

  const DefaultDropdownInput({
    super.key,
    required this.label,
    required this.hintText,
    required this.icon,
    required this.items,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(label, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 20),
        InputDecorator(
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColor.grey2),
            hintText: hintText,
            // hintStyle: Theme.of(context)
            //     .textTheme
            //     .headlineSmall
            //     ?.copyWith(color: AppColor.grey),
            border: const OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColor.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColor.primary),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              isExpanded: true,
              value: value,
              items: items,
              onChanged: onChanged,
              style: Theme.of(context).textTheme.headlineSmall,
              icon: const Icon(Icons.arrow_drop_down, color: AppColor.grey2),
            ),
          ),
        ),
      ],
    );
  }
}
