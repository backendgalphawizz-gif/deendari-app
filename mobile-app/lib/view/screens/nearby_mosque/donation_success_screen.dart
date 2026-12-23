import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../util/app_constants.dart';
import '../../../util/images.dart';
import '../../primartbutton/primary_button.dart';

class DonationSuccessScreen extends StatelessWidget {
  final String amount;
  final String trustName;
  final String transactionId;
  final String paymentMethod;
  final String date;
  final String categoryName;
  final int donationId;

  const DonationSuccessScreen({
    super.key,
    required this.amount,
    required this.trustName,
    required this.transactionId,
    required this.paymentMethod,
    required this.date,
    required this.categoryName,
    required this.donationId,
  });

  @override
  Widget build(BuildContext context) {
    Color textColor =
        Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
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
            Column(
              children: [
                const SizedBox(height: 60),
                // Success Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 60,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Image.asset(
                    Images.JazakAllah_Khair,
                    width: double.infinity,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Your contribution brings light and hope.".tr,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 30),

                // Receipt Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildRow("Amount Paid".tr, "₹$amount",
                            isAmount: true, textColor: textColor),
                        const Divider(height: 30),
                        _buildRow("Beneficiary Trust".tr, trustName,
                            textColor: textColor),
                        const SizedBox(height: 16),
                        _buildRow("Transaction Date".tr, date,
                            textColor: textColor),
                        const SizedBox(height: 16),
                        _buildRow("Transaction ID".tr, transactionId,
                            textColor: textColor),
                        const SizedBox(height: 8),
                        // Show selected donation category under the transaction ID
                        if (categoryName.isNotEmpty)
                          _buildRow("Category".tr, categoryName,
                              textColor: textColor),
                        const SizedBox(height: 16),

                        _buildRow("Payment Method".tr, paymentMethod,
                            textColor: textColor),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Color(0xFFE8F5E9).withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.chat_bubble_outline,
                                  size: 16, color: Colors.green),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  "Confirmation receipt has been sent via SMS"
                                      .tr,
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.green[800]),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // Buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // PrimaryBtn(
                      //   title: "Download PDF Receipt".tr,
                      //   onPressed: () async {
                      //     final url = Uri.parse(
                      //       '${AppConstants.BASE_URL}/api/donation/$donationId/invoice',
                      //     );
                      //     if (await canLaunchUrl(url)) {
                      //       await launchUrl(url,
                      //           mode: LaunchMode.externalApplication);
                      //     } else {
                      //       ScaffoldMessenger.of(context).showSnackBar(
                      //         SnackBar(
                      //           content: Text('Could not open receipt link'.tr),
                      //           backgroundColor: Colors.red,
                      //         ),
                      //       );
                      //     }
                      //   },
                      // ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                          Get.back();
                          Get.back(); // Back to trust
                        },
                        child: Text(
                          "Back to Trust".tr,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value,
      {bool isAmount = false, required Color textColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isAmount ? Colors.green[800] : textColor,
            fontWeight: isAmount ? FontWeight.bold : FontWeight.w600,
            fontSize: isAmount ? 20 : 14,
          ),
        ),
      ],
    );
  }
}
