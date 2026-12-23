// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_paypal/flutter_paypal.dart';
import 'package:flutter_paystack_plus/flutter_paystack_plus.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../services/cashfree_payment_service.dart';
import '../util/app_constants.dart';
import '../util/shard_prefrences.dart';

import '../data/model/response/donation_category_model.dart';
import '../data/model/response/donation_list_model.dart';
import '../data/model/response/payment_method_model.dart';
import '../data/repository/donation_repo.dart';
import '../helper/auth_service.dart';
import '../helper/route_helper.dart';
import '../view/base/custom_snackbar.dart';

class DonationController extends GetxController implements GetxService {
  final DonationRepo donationRepo;
  DonationController({required this.donationRepo});
  final TextEditingController emailController = TextEditingController();

  String? selectData;

  String? _paymentGatewayType;
  String? get paymentGatewayType => _paymentGatewayType;

  String? _paymentGatewayApiKey;
  String? get paymentGatewayApiKey => _paymentGatewayApiKey;

  String? _paymentGatewayApiSecret;
  String? get paymentGatewayApiSecret => _paymentGatewayApiSecret;

  int? _categoryId;
  int? get categoryId => _categoryId;

  int? _paymentMethodId;
  int? get paymentMethodId => _paymentMethodId;

  String? _paymentMode;
  String? get paymentMode => _paymentMode;

  @override
  void onInit() {
    _loadEmail();
    super.onInit();
  }

// local variable
  RxBool isCategoryListLoading = false.obs;
  RxBool isPaymentListLoading = false.obs;
  RxBool isDonatedListLoading = false.obs;
  RxBool isAddedLoading = false.obs;
  DonationCategoryModel? donationCategoryData;
  DonationListModel? donationListData;
  PaymentMethodModel? paymentListData;

  void _loadEmail() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedEmail = prefs.getString('selectedEmail');
    if (savedEmail != null && savedEmail.isNotEmpty) {
      emailController.text = savedEmail;
    }
  }

// get donation donation form here
  Future<void> donationCategoryListData() async {
    try {
      isCategoryListLoading(true);
      update();

      final response = await donationRepo.getDonationCategoryLisRepo();

      if (response.statusCode == 200) {
        donationCategoryData = DonationCategoryModel.fromJson(response.body);
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching data: $e");
      }
    } finally {
      isCategoryListLoading(false);
      update();
    }
  }

  Future<void> addDonation(categoryId, email, amount, paymentMethodId,
      {String? transactionId, String? orderId, String? paymentMethod}) async {
    try {
      isAddedLoading(true);
      update();
      isPaymentListLoading(true);
      isCategoryListLoading(true);
      final prefs = await SharedPreferences.getInstance();
      prefs.setString('selectedEmail', '$email');

      final map = <String, dynamic>{
        "category_id": categoryId,
        "email": email,
        "amount": amount,
        "payment_method_id": paymentMethodId,
      };
      if (transactionId != null && transactionId.isNotEmpty) {
        map["transaction_id"] = transactionId;
      }
      if (orderId != null && orderId.isNotEmpty) {
        map["order_id"] = orderId;
      }
      if (paymentMethod != null && paymentMethod.isNotEmpty) {
        map["payment_method"] = paymentMethod;
      }

      final response = await donationRepo.addDonationRepo(map: map);
      if (kDebugMode) {
        print("body: ${response.body}");
      }
      var decoded = json.decode(response.body);

      if (response.statusCode == 200 && response.body['status'] == true) {
        donatedListData();
        showCustomSnackBar("Payment Successfully", isError: false);
      } else {
        showCustomSnackBarWithTitle(
            '${response.statusCode}', decoded["message"] ?? 'Error');
        isAddedLoading(false);
        donatedListData();
        update();
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching data: $e");
      }
    } finally {
      // isAddedLoading(false);
      isPaymentListLoading(false);
      isCategoryListLoading(false);
      isAddedLoading(false);
      update();
    }
  }

// get donated list form here
  Future<void> donatedListData({String? selectedEmail}) async {
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();

    try {
      isDonatedListLoading(true);
      update();
      final prefs = await SharedPreferences.getInstance();
      var selectedEmailName =
          selectedEmail ?? prefs.getString('selectedEmail') ?? "";

      // final response = await donationRepo.getDonatedListLisRepo(
      //     "${AppConstants.DONATED_LIST}?email=$selectedEmailName&timezone=$currentTimeZone");

      final response = await donationRepo.getDonatedListLisRepo(
          selectedEmailName, currentTimeZone);

      if (response.statusCode == 200) {
        donationListData = DonationListModel.fromJson(response.body);
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching data: $e");
      }
    } finally {
      isDonatedListLoading(false);
      update();
    }
  }

// get donated list form here
  Future<void> paymentMethodListData() async {
    try {
      isPaymentListLoading(true);

      final response = await donationRepo.getPaymentMethodListRepo();

      if (response.statusCode == 200) {
        paymentListData = PaymentMethodModel.fromJson(response.body);
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching data: $e");
      }
    } finally {
      isPaymentListLoading(false);
      update();
    }
  }

  setPaymentGatewayValue(
      type, apiKey, apiSecret, categoryId, paymentMethodId, paymentMode) {
    _paymentGatewayType = type;
    _paymentGatewayApiKey = apiKey;
    _paymentGatewayApiSecret = apiSecret;
    _categoryId = categoryId;
    _paymentMethodId = paymentMethodId;
    _paymentMode = paymentMode;
    update();
  }

  paymentGateWayFun(BuildContext context, amount, email) {
    if (_paymentGatewayType == "paypal") {
      Get.to(() => UsePaypal(
          sandboxMode:
              _paymentMode == "sandbox" ? true : false, //set sandbox true,
          // sandboxMode: true,
          // clientId: "AW1TdvpSGbIM5iP4HJNI5TyTmwpY9Gv9dYw8_8yW5lYIbCqf326vrkrp0ce9TAqjEGMHiV3OqJM_aRT0",
          clientId: "$_paymentGatewayApiKey",
          secretKey: "$_paymentGatewayApiSecret",
          returnURL: "https://samplesite.com/return",
          cancelURL: "https://samplesite.com/cancel",
          transactions: [
            {
              "amount": {
                "total": '$amount',
                "currency": "USD",
                "details": {
                  "subtotal": '$amount',
                  "shipping": '0',
                  "shipping_discount": 0
                }
              },
              "description": "$email",
              "item_list": {
                "items": [
                  {
                    "name": "Donation Amount",
                    "quantity": 1,
                    "price": '$amount',
                    "currency": "USD"
                  }
                ],
              }
            }
          ],
          note: "Contact us for any questions on your order.",
          onSuccess: (Map params) async {
            addDonation(_categoryId, email, amount, _paymentMethodId)
                .then((value) {
              Get.toNamed(RouteHelper.getDonationListPageRoute("2"));
              update();
            });
            showCustomSnackBar("Payment Successfully", isError: false);
          },
          onError: (error) {
            showCustomSnackBar("Payment Error\n$error", isError: true);
          },
          onCancel: (params) {
            showCustomSnackBar("Payment Cancelled\n$params", isError: true);
          }));
      update();
    } else if (_paymentGatewayType == "stripe") {
      double data = double.parse(amount);
      final castPayment = double.parse((data * 100).toString()).round();
      makeStripePaymentFun(
          calculationAmount: '$castPayment',
          currency: 'USD',
          email: email,
          withoutCalculateAmount: data.toString());
      update();
    } else if (_paymentGatewayType == "paystack") {
      makePayStack(context, amount, email);

      update();
    } else if (_paymentGatewayType == "cashfree" ||
        _paymentGatewayType == "razorpay") {
      _payCategoryDonationWithCashfree(amount, email);
      update();
    } else {
      showCustomSnackBar("Payment Method Not Found", isError: true);
      update();
    }
  }

  @override
  void dispose() {
    donationCategoryData?.data?.clear();
    paymentListData?.data?.clear();
    paymentIntentData?.clear();
    super.dispose();
  }

  String? _selectEmail;
  String? get selectEmail => _selectEmail;

  String? _selectAmount;
  String? get selectAmount => _selectAmount;

  void setCheckoutContext(email, amount) {
    _selectEmail = email;
    _selectAmount = amount;
  }

  Future<void> _payCategoryDonationWithCashfree(
      dynamic amount, dynamic email) async {
    final parsedAmount = double.tryParse(amount.toString());
    if (parsedAmount == null || parsedAmount <= 0) {
      showCustomSnackBar("Please enter a valid amount", isError: true);
      return;
    }
    final token = await SharedPre.getStringValue(SharedPre.userToken);
    isAddedLoading(true);
    update();
    try {
      final result = await CashfreePaymentService.instance.pay(
        token: token,
        scopeKey:
            'category_donation:${_categoryId ?? ''}:${_paymentMethodId ?? ''}:$email:$parsedAmount',
        request: CashfreeCreateOrderRequest(
          purpose: CashfreePurpose.categoryDonation,
          amount: parsedAmount,
          customerEmail: email?.toString() ?? '',
          paymentMode: _paymentMode ?? AppConstants.CASHFREE_PAYMENT_MODE,
          paymentMethodId: _paymentMethodId,
          categoryId: _categoryId,
          description: 'Category Id : $_categoryId',
        ),
      );
      if (result.unauthorized) {
        AuthService.handleUnauthorized();
        return;
      }
      if (!result.isPaid) {
        showCustomSnackBar(result.message ?? 'Payment Failure', isError: true);
        return;
      }
      await addDonation(
        _categoryId,
        _selectEmail ?? email,
        _selectAmount ?? amount,
        _paymentMethodId,
        transactionId: result.transactionId,
        orderId: result.orderId,
        paymentMethod: 'cashfree',
      );
      Get.toNamed(RouteHelper.getDonationListPageRoute("2"));
    } finally {
      isAddedLoading(false);
      update();
    }
  }

  //stripe

  Map<dynamic, dynamic>? paymentIntentData;

  displayPaymentSheet(email, amount) async {
    try {
      await Stripe.instance.presentPaymentSheet();
      addDonation(_categoryId, email, amount, _paymentMethodId).then((value) {
        Get.toNamed(RouteHelper.getDonationListPageRoute("2"));
      });
      showCustomSnackBar("Payment Successfully", isError: false);
    } on Exception catch (e) {
      if (e is StripeException) {
        showCustomSnackBar('${e.error.localizedMessage}', isError: true);
      } else {
        showCustomSnackBar("Payment Cancelled \n$e", isError: true);
      }
    } catch (e) {
      if (kDebugMode) {
        print("exception $e");
        showCustomSnackBar("exception $e", isError: true);
      }
    }
  }

  createPaymentIntent(
      {required String amount, required String currency}) async {
    try {
      Map<String, dynamic> body = {
        "amount": amount,
        "currency": currency,
        'payment_method_types[]': 'card',
      };
      var response = await http.post(
        Uri.parse("https://api.stripe.com/v1/payment_intents"),
        body: body,
        headers: {
          "Authorization": "Bearer $_paymentGatewayApiSecret",
          "Content-Type": "application/x-www-form-urlencoded"
        },
      );
      return jsonDecode(response.body);
    } catch (e) {
      if (kDebugMode) {
        print("CONNECT YOUR INTERNET CONNECTION..error charging user$e");
        showCustomSnackBar("$e", isError: true);
      }
      showCustomSnackBar("$e", isError: true);
      // EasyLoading.showError("CONNECT YOUR INTERNET CONNECTION.. exception error charging user $e");
    }
  }

  Future<void> makeStripePaymentFun({
    required String calculationAmount,
    required String currency,
    required String email,
    required String withoutCalculateAmount,
  }) async {
    Stripe.publishableKey = "$_paymentGatewayApiKey";
    // Stripe.publishableKey = "pk_test_51NkfZPQcTOlW4IdimsgJedt6Yh48183nWQsWen9OoOQojmPGO1b9coUJXDky8HBPXyEhNcvoZ4QripbP5Ye8PL6R00bCZWDVQK";

    try {
      paymentIntentData = await createPaymentIntent(
          amount: calculationAmount, currency: currency);

      var gPay = PaymentSheetGooglePay(
        merchantCountryCode: currency,
        currencyCode: currency,
        testEnv: false,
      );

      if (paymentIntentData != null) {
        await Stripe.instance.initPaymentSheet(
            paymentSheetParameters: SetupPaymentSheetParameters(
          billingDetails: BillingDetails(name: "", email: email, phone: ""),
          billingDetailsCollectionConfiguration:
              const BillingDetailsCollectionConfiguration(
                  phone: CollectionMode.always,
                  email: CollectionMode.always,
                  name: CollectionMode.always,
                  attachDefaultsToPaymentMethod: false),
          style: ThemeMode.dark,
          merchantDisplayName: "Prospects",
          customerId: paymentIntentData!["customer"],
          paymentIntentClientSecret: paymentIntentData!["client_secret"],
          customerEphemeralKeySecret: paymentIntentData!["ephemeralKey"],
          googlePay: gPay,
        ));
        displayPaymentSheet(email, withoutCalculateAmount);
      }
    } catch (e, s) {
      if (kDebugMode) {
        print("exception:$e$s");
        showCustomSnackBar("exception $e $s", isError: true);
      }
    }
  }

//stripe
  bool initializingPayment = false;
//PayStack
  String generateRef() {
    final randomCode = Random().nextInt(3234234);
    return 'ref-$randomCode';
  }

  Future<void> makePayStack(BuildContext context, amount, email) async {
    final ref = generateRef();
    double data = double.parse(amount);
    final castPayment = double.parse((data * 100).toString()).round();

    try {
      return await FlutterPaystackPlus.openPaystackPopup(
        // publicKey: 'pk_test_d1f76f0f1becd6dfa958baa16fe1d48a2ddd94ab',
        publicKey: '$_paymentGatewayApiKey',
        context: context,
        secretKey: '$_paymentGatewayApiSecret',
        currency: 'ZAR',
        customerEmail: '$email',
        // amount: (1.12 * 100).toString(),
        amount: castPayment.toString(),
        reference: ref,
        callBackUrl: "https://paystack.com",
        onClosed: () {
          debugPrint('Could\'nt finish payment');
          showCustomSnackBar("Couldn't finish payment", isError: true);
        },
        onSuccess: () {
          addDonation(_categoryId, email, amount, _paymentMethodId)
              .then((value) {
            Get.toNamed(RouteHelper.getDonationListPageRoute("2"));
          });
          debugPrint('Payment successful');
          showCustomSnackBar("Payment Successfully", isError: false);
        },
      );
    } catch (e) {
      debugPrint(e.toString());
      showCustomSnackBar("Something Went Wrong \n${e.toString()}",
          isError: true);
    }
  }

// PayStack
}
