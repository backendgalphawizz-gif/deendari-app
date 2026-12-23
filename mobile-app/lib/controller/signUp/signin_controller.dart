import 'dart:async';
import 'package:deenverse/helper/route_helper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../controller/otp_controller.dart' show OTPVerifyController;
import '../../data/model/response/config_model.dart';
import '../../util/ApiString.dart';
import '../../util/api_services.dart';
import '../../util/shard_prefrences.dart';
import '../../widgets/ToastMessages.dart';
import '../appBase_controller.dart';

class SignupController extends AppBaseController {
  bool isHidden = true;

  var phone = '';

  String login = 'Email';
  int num = 0;

  RxBool isLoading = false.obs;

  final verifyOTPC = Get.find<OTPVerifyController>();

  // User? userData;

  @override
  Future<void> onInit() async {
    // TODO: implement onInit
    super.onInit();
    mobileCtr.text = verifyOTPC.mobile;

    // config();
    // TODO: implement initState
  }

  void togglePaaswordView() {
    isHidden = !isHidden;
  }

  TextEditingController nameCtr = TextEditingController();

  TextEditingController mobileCtr = TextEditingController();

  TextEditingController emailCtr = TextEditingController();

  TextEditingController companyCtr = TextEditingController();

  String? countryDialCode = "+91";

  ConfigModel? configData = ConfigModel();

  // Future<void> config() async {
  //   apiBaseHelper.getAPICall(userConfig).then((getData) {
  //     print(getData);
  //     configData = ConfigModel.fromJson(getData);
  //     SharedPre.setValue(SharedPre.userData, configData?.toJson());
  //   });
  // }

  Rx<DateTime> selectedDate = Rx<DateTime>(DateTime.now());

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.black,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.black,
              ),
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedDate.value) {
      selectedDate.value = picked;
    }
  }

  // Select options for married field
  final marrieditems = [
    const DropdownMenuItem(
        value: "single",
        child: Text(
          "Single",
        )),
    const DropdownMenuItem(
      value: "married",
      child: Text(
        "Married",
      ),
    ),
  ];
  RxString gender = 'Male'.obs;
  RxString marital = 'Married'.obs;
  // Select options for gender field
  final genderItems = [
    const DropdownMenuItem(
      value: "male",
      child: Text(
        "Male",
      ),
    ),
    const DropdownMenuItem(
      value: "female",
      child: Text(
        "Female",
      ),
    ),
  ];

  void updateGenderType(String value) {
    gender.value = value;
    update();
  }

  void updateMaritalType(String value) {
    marital.value = value;
    update();
  }

  final formKey = GlobalKey<FormState>();

  Future<void> signUp() async {
    isLoading.value = true;

    var param = {
      'name': nameCtr.text,
      'email': emailCtr.text,
      'mobile': mobileCtr.text,
      'country': "110",
      'country_phonecode': (countryDialCode?.replaceAll('+', '')).toString(),
      'gender': gender.value.toString(),
      'marital_status': marital.value.toString(),
      'date_of_birth': DateFormat('dd-MM-yyyy').format(DateTime.parse(selectedDate.toString())),
      'company_id': companyCtr.text,
    };
    apiBaseHelper.postAPICall(getUserLogin, param).then((getData) {

      try {
        dynamic error = getData['status'];
        if (error) {
          String msg = getData['message'];
          SharedPre.setValue(SharedPre.userToken, getData['token']);
          SharedPre.setValue(SharedPre.isLogin, true);
          ToastMessage.show(msg);
          Get.offAllNamed(RouteHelper.mobilenumber);
        } else {
          String msg = getData['message'];
          ToastMessage.show(msg);
        }
      }finally{
        isLoading.value = false;
      }
    });
  }
}