import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../controller/coin_history_controller.dart';
import '../../../controller/coupon_code_controller.dart';
import '../../../controller/edit_profile_controller.dart';
import '../../../controller/ledearboard_controller.dart';
import '../../../controller/reffreal_controller.dart';
import '../../../data/repository/coin_history_repo.dart';
import '../../../data/repository/ledearboard_repo.dart';
import '../../primartbutton/primary_button.dart';

class EarnCoinScreen extends StatefulWidget {
  const EarnCoinScreen({super.key});

  @override
  State<EarnCoinScreen> createState() => _EarnCoinScreenState();
}

class _EarnCoinScreenState extends State<EarnCoinScreen> {
  final profileController = Get.find<EditProfileController>();
  final coinController = Get.put(CoinHistoryController());
  final pointController = Get.put(CoinController(repo: CoinRepo()));
  final LeaderboardController controller =
      Get.put(LeaderboardController(repo: LeaderboardRepo()));

  final RxString selectedTab = 'referral'.obs;

  @override
  void initState() {
    super.initState();
    coinController.fetchCoinHistory();
    pointController.fetchHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/icon/appbarbackground.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Earn Coin', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            children: [
              Image.asset('assets/icon/reft_and_earn.png', height: 200),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/icon/coin_icon.png'),
                  const SizedBox(width: 8),
                  Obx(() => Text(
                        '${controller.totalPoints.value}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      )),
                ],
              ),

              const ReferralCodeWidget(),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Left side - Text
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Your referral Code",
                            style: TextStyle(color: Colors.grey, fontSize: 14)),
                        const SizedBox(height: 4),
                        Obx(() => profileController.isLoading.value
                            ? const CircularProgressIndicator(strokeWidth: 2)
                            : Text(
                                profileController.referralCode.value,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              )),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        if (profileController.referralCode.isNotEmpty) {
                          Clipboard.setData(ClipboardData(
                              text: profileController.referralCode.value));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Code copied")),
                          );
                        }
                      },
                      child: const Text(
                        "Copy Code",
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              /// ----------------- TOGGLE SECTION -------------------
              Obx(() => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ToggleButtons(
                      //   isSelected: [
                      //     selectedTab.value == 'referral',
                      //     selectedTab.value == 'coin'
                      //   ],
                      //   onPressed: (index) {
                      //     selectedTab.value = index == 0 ? 'referral' : 'coin';
                      //   },
                      //   borderRadius: BorderRadius.circular(8),
                      //   children: const [
                      //     Padding(
                      //       padding: EdgeInsets.symmetric(horizontal: 12),
                      //       child: Text("Referral History"),
                      //     ),
                      //     Padding(
                      //       padding: EdgeInsets.symmetric(horizontal: 12),
                      //       child: Text("Coin History"),
                      //     ),
                      //   ],
                      // ),
                      if (coinController.historyList.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            "Referral History",
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                      const SizedBox(height: 12),
                      if (selectedTab.value == 'referral')
                        coinController.isLoading.value
                            ? const Center(
                                child: CircularProgressIndicator(
                                    color: Colors.green))
                            : ListView.separated(
                                itemCount: coinController.historyList.length,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1, thickness: 0.5),
                                itemBuilder: (context, index) {
                                  final item =
                                      coinController.historyList[index];
                                  return ListTile(
                                    title: Text("User: ${item.refereeName}"),
                                    subtitle:
                                        Text("Email: ${item.referrerEmail}"),
                                    trailing: Text(
                                      item.date,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  );
                                },
                              )
                      else
                        pointController.isLoading.value
                            ? const Center(
                                child: CircularProgressIndicator(
                                    color: Colors.green))
                            : ListView.separated(
                                itemCount:
                                    pointController.coinHistoryList.length,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1, thickness: 0.5),
                                itemBuilder: (context, index) {
                                  final item =
                                      pointController.coinHistoryList[index];
                                  return ListTile(
                                    title:
                                        Text("Activity: ${item.activityType}"),
                                    subtitle: Text("Points: +${item.points}"),
                                    trailing: Text(
                                      item.createdAt.split('T').first,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  );
                                },
                              )
                    ],
                  )),

              const SizedBox(height: 16),

              PrimaryBtn(
                title: "Share Code",
                onPressed: () {
                  String referralCode = profileController.referralCode.value;
                  String message =
                      "Join me on Zabi App! Use my referral code $referralCode to get rewards.\nDownload here: https://zabi.app.link/download";
                  Share.share(message);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class CoinHistoryScreen extends StatelessWidget {
  final CoinController coinController =
      Get.put(CoinController(repo: CoinRepo()));

  @override
  Widget build(BuildContext context) {
    coinController.fetchHistory();

    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Points History', style: TextStyle(color: Colors.white)),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/icon/appbarbackground.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() {
          return Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ToggleButtons(
                //   isSelected: [
                //     coinController.selectedTab.value == 'coin',
                //     coinController.selectedTab.value == 'referral'
                //   ],
                //   onPressed: (index) {
                //     coinController.toggleTab(index == 0 ? 'coin' : 'referral');
                //   },
                //   borderRadius: BorderRadius.circular(12),
                //   children: const [
                //     Padding(
                //       padding: EdgeInsets.symmetric(horizontal: 20),
                //       child: Text("Coin History"),
                //     ),
                //     Padding(
                //       padding: EdgeInsets.symmetric(horizontal: 20),
                //       child: Text("Referral History"),
                //     ),
                //   ],
                // ),
                Container(
                  color: Colors.red,
                  width: MediaQuery.of(context).size.width * 90 / 100,
                  child: Center(
                    child: Obx(() => ToggleButtons(
                          isSelected: [
                            coinController.selectedTab.value == 'coin',
                            coinController.selectedTab.value == 'referral'
                          ],
                          onPressed: (index) {
                            coinController
                                .toggleTab(index == 0 ? 'coin' : 'referral');
                          },
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.grey, // Text color when not selected
                          selectedColor:
                              Colors.white, // Text color when selected
                          fillColor: Theme.of(context)
                              .primaryColor, // Background when selected
                          borderColor: Theme.of(context).primaryColor,
                          selectedBorderColor: Theme.of(context).primaryColor,
                          constraints: const BoxConstraints(
                              minHeight: 40, minWidth: 130),
                          children: const [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text("Coin History"),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text("Referral History"),
                            ),
                          ],
                        )),
                  ),
                ),
                const SizedBox(height: 20),
                if (coinController.selectedTab.value == 'coin')
                  coinController.isLoading.value
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.green))
                      : Expanded(
                          child: ListView.separated(
                            itemCount: coinController.coinHistoryList.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final item =
                                  coinController.coinHistoryList[index];
                              return ListTile(
                                title: Text("Activity: ${item.activityType}"),
                                subtitle:
                                    Text("Reference ID: ${item.referenceId}"),
                                trailing: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text("+${item.points} pts",
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green)),
                                    const SizedBox(height: 4),
                                    Text(item.createdAt.split('T').first),
                                  ],
                                ),
                              );
                            },
                          ),
                        )
                else
                  const Text(
                    'Referral History UI Coming Soon...',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class ReferralCodeWidget extends StatelessWidget {
  const ReferralCodeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ReferralController());

    // Call API once widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchReferralCode();
    });

    return Obx(() => controller.referralCode.value == null ||
            controller.referralCode.value == ""
        ? SizedBox.shrink()
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left side
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Your referral Coupon code",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    controller.isLoading.value
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  controller.referralCode.value,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                GestureDetector(
                                  onTap: () {
                                    Clipboard.setData(
                                      ClipboardData(
                                        text: controller.referralCode.value,
                                      ),
                                    );

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Coupon copied"),
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    "Copy Code",
                                    style: TextStyle(
                                      color: Colors.blue,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ],
                ),
                const VerticalDivider(
                    width: 32, thickness: 1, color: Colors.grey),
                // GestureDetector(
                //   onTap: () {
                //     if (controller.referralCode.isNotEmpty) {
                //       Clipboard.setData(
                //           ClipboardData(text: controller.referralCode.value));
                //       ScaffoldMessenger.of(context).showSnackBar(
                //         const SnackBar(content: Text("Code copied")),
                //       );
                //     }
                //   },
                //   child: const Text(
                //     "Copy Code",
                //     style: TextStyle(
                //       color: Colors.blue,
                //       fontWeight: FontWeight.w600,
                //     ),
                //   ),
                // ),
              ],
            ),
          ));
  }
}
