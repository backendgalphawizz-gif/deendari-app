import 'package:deenverse/view/base/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';

import '../../../controller/subscription_controller.dart';
import '../../../data/repository/subcription_repo.dart';
import '../../../theme/app_color.dart';
import '../../../theme/dark_theme.dart';

class SubscriptionHistoryScreen extends StatelessWidget {
  final controller =
      Get.put(SubscriptionController(subscriptionRepo: SubscriptionRepo()));

  @override
  Widget build(BuildContext context) {
    controller.fetchSubscription();
    controller.subscribeFeature();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: CustomAppBar(
        title: 'My Subscription',
        isBackButtonExist: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.green));
        }

        final subscription = controller.subscriptionData.value;

        if (subscription == null) {
          return const Center(
            child: Text(
              'No active subscription found.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Plan Name
                  Text(
                    subscription.plan?.name ?? 'N/A',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColor.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Html(
                    data: subscription.plan?.description ?? '',
                  ),
                  const SizedBox(height: 5),
                  const Divider(),
                  _buildInfoRow(
                      Icons.check_circle, "Status", subscription.status ?? ''),
                  _buildInfoRow(Icons.date_range, "Start Date",
                      subscription.startDate ?? ''),
                  _buildInfoRow(
                      Icons.event, "End Date", subscription.endDate ?? ''),
                  _buildInfoRow(Icons.currency_rupee, "Price",
                      "₹${subscription.subPlan?.price ?? '0'}"),
                  if (subscription.subPlan?.itemsIncluded != null &&
                      subscription.subPlan!.itemsIncluded!.isNotEmpty) ...[
                    const Divider(),
                    const Text(
                      "Features Included",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children:
                          subscription.subPlan!.itemsIncluded!.map((item) {
                        return SizedBox(
                          width: MediaQuery.of(context).size.width / 2.4,
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle,
                                  size: 18, color: Colors.green),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  item,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],

                  // _buildInfoRow(Icons.receipt, "Transaction ID", subscription.transactionId ?? ''),
                  // _buildInfoRow(Icons.payment, "Payment Method", subscription.paymentMethod ?? ''),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: AppColor.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
