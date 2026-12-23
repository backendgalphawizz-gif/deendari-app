import 'dart:async';
import 'dart:convert';

import 'package:deenverse/util/app_constants.dart';
import 'package:deenverse/view/base/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../controller/plan_controller.dart';
import '../../../controller/plan_detail_controller.dart';
import '../../../controller/subscription_controller.dart';
import '../../../data/model/response/olan_detail.dart';
import '../../../helper/auth_service.dart';
import '../../../services/cashfree_payment_service.dart';
import '../../../data/repository/subcription_repo.dart';
import '../../../helper/route_helper.dart';
import '../../../util/shard_prefrences.dart';
import '../../primartbutton/primary_button.dart';
import '../../../view/base/custom_snackbar.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  int? _selectedPlanIndex;
  PlanModel? _selectedPlan;
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;
  final PlanController planController = Get.put(PlanController());

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.9);

    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (planController.plans.isNotEmpty) {
        if (_currentPage < planController.plans.length - 1) {
          _currentPage++;
        } else {
          _currentPage = 0;
        }
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 500), // smooth 0.5s animation
          curve: Curves.easeInOut,
        );
      }
    });
  }

/*  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.9);
    // controller.fetchPlanDetail(widget.planId);
    _pageController = PageController(viewportFraction: 0.9);

    _timer = Timer.periodic(const Duration(seconds: 2), (Timer timer) {
      if (planController.plans.isNotEmpty) {
        if (_currentPage < planController.plans.length - 1) {
          _currentPage++;
        } else {
          _currentPage = 0;
        }
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(seconds: 1000),
          curve: Curves.easeInOut,
        );
      }
    });

   }*/

  @override
  Widget build(BuildContext context) {
    final PlanController planController = Get.put(PlanController());
    final PlanDetailController planControllerDetail =
        Get.put(PlanDetailController());
    planController.fetchPlans();
    planControllerDetail.fetchReferralCode();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                  child: Image.asset(
                    'assets/icon/plan_bg.png',
                    height: 350,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 16,
                  left: 16,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      child: const Icon(Icons.arrow_back,
                          size: 20, color: Colors.white),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 20,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD6C99A),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Get.toNamed(RouteHelper.subscriptionHistory);
                      },
                      child: const Text(
                        'Subscription History',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            Image.asset(
              'assets/icon/plans.png',
              // height: 50,width: 50,
              fit: BoxFit.cover,
            ),
            // const SizedBox(height: 10),

            Expanded(
              child: Obx(() {
                if (planController.isLoading.value) {
                  return const Center(
                      child: CircularProgressIndicator(color: Colors.green));
                }

                final plans = planController.plans;
                if (plans.isEmpty) return SizedBox();

                return PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    _currentPage = index;
                  },
                  itemBuilder: (context, index) {
                    final actualIndex = index % plans.length;
                    final plan = plans[actualIndex];
                    final double dailyRate =
                        double.tryParse(plan.price ?? '0')! / 365;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8.0, vertical: 16.0),
                      child: SingleChildScrollView(
                        child: _buildPlanCard(
                          description: plan.description,
                          discount: plan.discount,
                          title: plan.name ?? '',
                          price: '₹${plan.price} / ${plan.durationInDays} days',
                          subtitle: 'Only day',
                          isBestPrice: actualIndex == 0,
                          isSelected: _selectedPlanIndex == actualIndex,
                          onTap: () {
                            Get.to(
                                () => PlanDetailScreen(planId: plan.id ?? 0));
                          },
                        ),
                      ),
                    );
                  },
                );
              }),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard({
    required String title,
    required String price,
    required String subtitle,
    required dynamic discount,
    required dynamic description,
    bool isBestPrice = false,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        width: double.infinity,
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFFD6C99A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.teal : Colors.transparent,
            width: 2,
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Expanded to let content grow with height
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.black
                              : const Color(0xFF1C1C1E),
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (description != null &&
                          description.toString().isNotEmpty)
                        Html(
                          data: description.toString(),
                          style: {
                            "p": Style(margin: Margins.zero),
                            "br": Style(margin: Margins.zero),
                          },
                        ),

                      const SizedBox(height: 6),
                      // Text("Discount: $discount"),
                    ],
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),

            /// Positioned image
            Positioned(
              bottom: 0,
              right: 0,
              child: Image.asset(
                "assets/icon/subscription_plan_field.png",
                width: 60,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlanDetailScreen extends StatefulWidget {
  final int planId;

  const PlanDetailScreen({super.key, required this.planId});

  @override
  State<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends State<PlanDetailScreen> {
  final PlanDetailController controller = Get.put(PlanDetailController());
  final PlanController planController = Get.put(PlanController());

  bool _paymentInProgress = false;
  int? _selectedPlanIndex;
  SubPlanModel? _selectedPlan;
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    controller.fetchPlanDetail(widget.planId);
    _pageController = PageController(viewportFraction: 0.9);

    _timer = Timer.periodic(const Duration(seconds: 2), (Timer timer) {
      if (planController.plans.isNotEmpty) {
        if (_currentPage < planController.plans.length - 1) {
          _currentPage++;
        } else {
          _currentPage = 0;
        }
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openCashfreeCheckout({
    required String id,
    required String name,
    required String price,
  }) async {
    if (_paymentInProgress) return;
    final amount = double.tryParse(price) ?? 0;
    if (amount <= 0) {
      showCustomSnackBar('Please enter a valid amount', isError: true);
      return;
    }
    setState(() => _paymentInProgress = true);
    final token = await SharedPre.getStringValue(SharedPre.userToken);
    try {
      final result = await CashfreePaymentService.instance.pay(
        token: token,
        scopeKey: 'plan_purchase:$id:$amount',
        request: CashfreeCreateOrderRequest(
          purpose: CashfreePurpose.planPurchase,
          amount: amount,
          subPlanId: int.tryParse(id),
          description: name,
        ),
      );
      if (!mounted) return;
      if (result.unauthorized) {
        AuthService.handleUnauthorized();
        return;
      }
      if (!result.isPaid) {
        showCustomSnackBar(result.message ?? 'Payment failed', isError: true);
        return;
      }
      await _purchasePlan(
        paymentId: result.transactionId ?? '',
        orderId: result.orderId ?? '',
        planId: _selectedPlan?.id.toString() ?? id,
        amount: amount,
      );
    } catch (e) {
      showCustomSnackBarWithTitle('Error', 'Something went wrong: $e');
    } finally {
      if (mounted) setState(() => _paymentInProgress = false);
    }
  }

  Future<void> _purchasePlan({
    required String paymentId,
    required String orderId,
    required String planId,
    required double amount,
  }) async {
    const String apiUrl = "${AppConstants.BASE_URL}/api/plan-purchase";
    String token = await SharedPre.getStringValue(SharedPre.userToken);

    final requestData = {
      'sub_plan_id': planId,
      'transaction_id': paymentId,
      'order_id': orderId,
      'payment_method': 'online',
    };

    print("Request Headers: ${{
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    }}");

    print("Request Body: $requestData");

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestData),
      );

      print("Response Body: ${response.body}");

      if (response.statusCode == 401 || response.statusCode == 403) {
        AuthService.handleUnauthorized();
        return;
      }
      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        showCustomSnackBar("Plan purchased successfully!", isError: false);
        final SubscriptionController controller = Get.put(
            SubscriptionController(subscriptionRepo: SubscriptionRepo()));
        controller.subscribeFeature();
      } else {
        showCustomSnackBarWithTitle(
            "Error", "Server error: ${response.statusCode}");
      }
    } catch (e) {
      showCustomSnackBarWithTitle("Error", "Something went wrong: $e");
    }
  }

  TextEditingController _couponController = TextEditingController();
  Map<int, TextEditingController> _couponControllers = {};

  List<Map<String, String>> coupons = [
    {"name": "SAVE10", "title": "Get 10% Off", "discount": "10% Discount"},
    {"name": "FLAT50", "title": "Flat ₹50 Off", "discount": "₹50 Discount"},
    {"name": "FREESHIP", "title": "Free Shipping", "discount": "Free Delivery"},
  ];

  void _showCouponList() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Obx(() {
          if (controller.isCouponLoading.value) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.green));
          }

          if (controller.couponList.isEmpty) {
            return const Center(child: Text("No Coupons Available"));
          }

          return ListView.builder(
            itemCount: controller.couponList.length,
            itemBuilder: (context, index) {
              final coupon = controller.couponList[index];

              return ListTile(
                title: Text(coupon.code ?? ""),
                subtitle: Text(coupon.description ?? ""),
                trailing: Text(
                  "${coupon.discountValue ?? ""} ${coupon.discountType ?? ""}",
                ),
                onTap: () {
                  _couponController.text = coupon.code ?? "";
                  controller.selectedCoupon.value = coupon; // ✅ store coupon
                  Navigator.pop(context);
                },
              );
            },
          );
        });
      },
    );
  }

  void _applyCoupon() {
    String enteredCoupon = _couponController.text;
    print("Applied Coupon: $enteredCoupon");
    // Add validation logic here
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "Plan Details",
        isBackButtonExist: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.green));
        }

        final plan = controller.planDetail;
        final subplans = controller.subplans;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// PLAN NAME
                Text(
                  plan['name'] ?? '',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),

                /// PLAN DESCRIPTION
                Html(data: plan['description'] ?? ''),

                /// SUBSCRIPTION CARDS
                ListView.builder(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(), // Entire page handles scrolling
                  itemCount: subplans.length,
                  itemBuilder: (context, index) {
                    final sub = subplans[index];
                    double price =
                        double.tryParse(sub['price'].toString()) ?? 0;
                    bool isPurchased = plan['isPurchased'] == true;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withOpacity(.04), // Softer, minimalist shadow
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          )
                        ],
                        border:
                            Border.all(color: Colors.grey.shade100, width: 1),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// TOP COLORED HEADER (Includes Price & Badges)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            color: Theme.of(context)
                                .primaryColor, // Solid, clean premium color
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// NAME AND BADGE ROW
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        sub['name'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        sub['type']
                                            .toString()
                                            .replaceAll('_', ' ')
                                            .toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    )
                                  ],
                                ),

                                const SizedBox(height: 4),

                                Obx(() {
                                  double finalPrice =
                                      controller.calculateFinalPrice(price);
                                  bool hasDiscount =
                                      controller.apiDiscount.value > 0 ||
                                          controller.selectedCoupon.value !=
                                              null;

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            "₹${finalPrice.toStringAsFixed(0)}",
                                            style: const TextStyle(
                                              fontSize: 28,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                              letterSpacing: -1,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          if (hasDiscount)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 6.0),
                                              child: Text(
                                                "₹$price",
                                                style: const TextStyle(
                                                  decoration: TextDecoration
                                                      .lineThrough,
                                                  decorationColor:
                                                      Colors.white70,
                                                  color: Colors.white70,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      if (hasDiscount) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          "You saved ₹${(price - finalPrice).toStringAsFixed(0)} 🎉",
                                          style: TextStyle(
                                            color:
                                                Colors.white.withOpacity(0.9),
                                            fontWeight: FontWeight.w500,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ]
                                    ],
                                  );
                                }),
                              ],
                            ),
                          ),

                          /// BOTTOM WHITE CONTENT AREA (Minimal Layout)
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// COUPON FIELD
                                if (!isPurchased) ...[
                                  TextField(
                                    controller: _couponControllers.putIfAbsent(
                                      sub['id'],
                                      () => TextEditingController(),
                                    ),
                                    onTap: () {
                                      _showCouponList();
                                    },
                                    onChanged: (value) {
                                      if (value.isEmpty) {
                                        controller.apiDiscount.value = 0;
                                        controller.isCouponValid.value = false;
                                      } else if (value.length >= 4) {
                                        controller.verifyCouponCode(value);
                                      }
                                    },
                                    decoration: InputDecoration(
                                      hintText: "Apply Coupon Code",
                                      hintStyle: TextStyle(
                                          color: Colors.grey.shade400,
                                          fontSize: 14),
                                      prefixIcon: Icon(
                                          Icons.local_offer_outlined,
                                          color: Colors.grey.shade500,
                                          size: 20),
                                      filled: true,
                                      fillColor: Colors.grey.shade50,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 16),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Colors.grey.shade200),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Colors.grey.shade200),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color:
                                                Theme.of(context).primaryColor),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                ],

                                /// ITEMS INCLUDED (Listed one-by-one vertically, minimal styling)
                                if (sub['items_included'] != null &&
                                    sub['items_included'] is List &&
                                    (sub['items_included'] as List).isNotEmpty)
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: List.generate(
                                      (sub['items_included'] as List).length,
                                      (i) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 14.0),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              Icons.check_circle_rounded,
                                              size: 20,
                                              color: Theme.of(context)
                                                  .primaryColor,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                sub['items_included'][i],
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey.shade800,
                                                  fontWeight: FontWeight.w500,
                                                  height: 1.4,
                                                ),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                const SizedBox(height: 16),

                                /// SUBSCRIBE BUTTON
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: PrimaryBtn(
                                    title: !isPurchased
                                        ? "Subscribe Now"
                                        : "Subscribed",
                                    onPressed: !isPurchased && !_paymentInProgress
                                        ? () {
                                            double price = double.tryParse(
                                                    sub['price'].toString()) ??
                                                0;
                                            double finalPrice = controller
                                                .calculateFinalPrice(price);

                                            _selectedPlan = SubPlanModel(
                                              id: sub['id'],
                                              planId: sub['plan_id'],
                                              name: sub['name'],
                                              type: sub['type'],
                                              price: finalPrice.toString(),
                                              discount: sub['discount'],
                                            );

                                            _openCashfreeCheckout(
                                              id: sub['id'].toString(),
                                              name: sub['name'] ?? '',
                                              price: finalPrice.toString(),
                                            );
                                          }
                                        : () {},
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
