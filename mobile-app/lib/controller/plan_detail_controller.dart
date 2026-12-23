import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../data/model/CouponCodeLIstModel.dart';
import '../helper/auth_interceptor.dart';
import '../util/app_constants.dart';
import '../util/shard_prefrences.dart';

class PlanDetailController extends GetxController {
  var isLoading = true.obs; // for plan detail
  var isCouponLoading = false.obs; // ✅ separate loading

  var planDetail = {}.obs;
  var subplans = [].obs;

  Rx<CouponCodeListModel?> couponModel = Rx<CouponCodeListModel?>(null);
  RxList<HaramCode> couponList = <HaramCode>[].obs;
  RxString referralCode = "".obs;

  Rx<HaramCode?> selectedCoupon = Rx<HaramCode?>(null);

  Future<void> fetchPlanDetail(int planId) async {
    isLoading.value = true;
    String? userId = await SharedPre.getValue('userId');
    try {
      final response = await DioFactory.create().get(
        '${AppConstants.BASE_URL}/api/plan-details/$planId?user_id=$userId',
      );
      print("adjakdhajsda $response");
      print("${AppConstants.BASE_URL}/api/plan-details/$planId");
      if (response.statusCode == 200 && response.data['status'] == true) {
        final data = response.data['data'];
        planDetail.value = data;
        subplans.value = data['subplans'];
      }
    } catch (e) {
      print('Error fetching plan detail: $e');
    }
    isLoading.value = false;
  }

  Future<void> fetchReferralCode() async {
    isCouponLoading.value = true;

    try {
      final token = await SharedPre.getStringValue(SharedPre.userToken);

      final response = await http.get(
        Uri.parse('${AppConstants.BASE_URL}/api/coupanCodesList'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        couponModel.value = couponCodeListModelFromJson(response.body);

        if (couponModel.value?.status == true) {
          couponList.value = couponModel.value?.data?.haramCodes ?? [];
        }
      }
    } catch (e) {
      print("Coupon API Error: $e");
    } finally {
      isCouponLoading.value = false;
    }
  }

  RxDouble apiDiscount = 0.0.obs;
  RxBool isCouponValid = false.obs;
  Future<void> verifyCouponCode(String code) async {
    if (code.isEmpty) {
      apiDiscount.value = 0;
      isCouponValid.value = false;
      return;
    }

    isCouponLoading.value = true;
    selectedCoupon.value = null;

    try {
      final response = await DioFactory.create().get(
        "${AppConstants.BASE_URL}/api/referralDetails?coupon_code=$code",
      );

      if (response.statusCode == 200 && response.data['status'] == true) {
        apiDiscount.value = double.tryParse(
                response.data['data']['coupon_discount'].toString()) ??
            0;

        isCouponValid.value = true;
      } else {
        apiDiscount.value = 0;
        isCouponValid.value = false;
      }
    } catch (e) {
      apiDiscount.value = 0;
      isCouponValid.value = false;
    } finally {
      isCouponLoading.value = false;
    }
  }

  double calculateFinalPrice(double originalPrice) {
    if (apiDiscount.value > 0) {
      double finalPrice = originalPrice - apiDiscount.value;
      return finalPrice < 0 ? 0 : finalPrice;
    }
    if (selectedCoupon.value != null) {
      double discountValue =
          double.tryParse(selectedCoupon.value!.discountValue ?? "0") ?? 0;
      if (selectedCoupon.value!.discountType == "percent") {
        double finalPrice =
            originalPrice - ((originalPrice * discountValue) / 100);
        return finalPrice < 0 ? 0 : finalPrice;
      }
      if (selectedCoupon.value!.discountType == "flat") {
        double finalPrice = originalPrice - discountValue;
        return finalPrice < 0 ? 0 : finalPrice;
      }
    }
    return originalPrice;
  }
}
