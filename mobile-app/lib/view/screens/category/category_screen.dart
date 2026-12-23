// ignore_for_file: deprecated_member_use

import 'package:deenverse/controller/category_controller.dart';
import 'package:deenverse/controller/quran_settings_controller.dart';
import 'package:deenverse/helper/route_helper.dart';
import 'package:deenverse/util/images.dart';
import 'package:deenverse/view/base/custom_app_bar.dart';
import 'package:deenverse/view/screens/category/widget/grid_view_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controller/subscription_controller.dart';
import '../../../data/repository/subcription_repo.dart';
import '../../../theme/app_color.dart';
import '../../../theme/dark_theme.dart';
import '../../../util/dimensions.dart';
import '../profile/subscription_screen.dart';

class CategoryScreen extends StatefulWidget {
  final bool appBackButton;
  CategoryScreen({super.key, required this.appBackButton});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final CategoryListController categoryListController =
      Get.put(CategoryListController());

  final SubscriptionController subscriptionController =
      Get.put(SubscriptionController(subscriptionRepo: SubscriptionRepo()));

  void showDialogBox(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: const Text(
            'This feature is lock because you have not buy any plans'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Logout Button
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => SubscriptionScreen()));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Ok',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'all_category'.tr,
        isBackButtonExist: widget.appBackButton == true ? true : false,
        // actions: [
        //   GetBuilder<CategoryListController>(
        //     builder: (categoryListController) {
        //       return Obx(
        //         () => IconButton(
        //           onPressed: () {
        //             // if (categoryListController.isCategoryChange.value == true) {
        //             //   categoryListController.saveBoolLocally(false);
        //             // } else {
        //             //   categoryListController.saveBoolLocally(true);
        //             // }
        //             // categoryListController.getBoolLocally();
        //           },
        //           icon: categoryListController.isCategoryChange.value == true
        //               ? SvgPicture.asset(
        //                   Images.Icon_Line,
        //                   color: Get.isDarkMode
        //                       ? Theme.of(context).textTheme.bodyMedium!.color
        //                       : Theme.of(context).cardColor,
        //                   height: 25,
        //                 )
        //               : SvgPicture.asset(
        //                   Images.Icon_Grid,
        //                   color: Get.isDarkMode
        //                       ? Theme.of(context).textTheme.bodyMedium!.color
        //                       : Theme.of(context).cardColor,
        //                   height: 25,
        //                 ),
        //         ),
        //       );
        //     },
        //   )
        // ],
      ),
      // categoryListController.isCategoryChange.value == false
      //     ? Padding(
      //         padding: const EdgeInsets.symmetric(
      //           horizontal: Dimensions.PADDING_SIZE_EXTRA_SMALL,
      //         ),
      //         child: Column(
      //           children: [
      //             // audio ===>
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.recters);
      //               },
      //               itemName: "audio_quran".tr,
      //               itemImage: Images.Iocn_Audio,
      //               iconHeight: 40,
      //             ),
      //
      //             // quibla item ===>
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.compass);
      //               },
      //               itemName: "compass".tr,
      //               itemImage: Images.Icon_Qibla,
      //             ),
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.calenderS);
      //               },
      //               itemName: "Calendar".tr,
      //               itemImage: Images.Icon_Calender,
      //             ),
      //
      //             // near by mosque item ===>
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.nearByMosque);
      //               },
      //               itemName: "nearby".tr,
      //               itemImage: Images.Icon_near_mosque,
      //             ),
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.library);
      //               },
      //               itemName: "Custom Library".tr,
      //               itemImage: Images.Icon_near_mosque,
      //             ),
      //
      //             // quran  item ===>
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.suraList);
      //               },
      //               itemName: "quran".tr,
      //               itemImage: Images.Icon_Quran,
      //             ),
      //
      //             // dikir  item ===>
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.dhikr);
      //               },
      //               itemName: "dikir".tr,
      //               itemImage: Images.Icon_Dikir,
      //             ),
      //
      //             // dua item ===>
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.duaCategory);
      //               },
      //               itemName: "dua".tr,
      //               itemImage: Images.Icon_Dua,
      //             ), // dua item ===>
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.leaderboard);
      //               },
      //               itemName: "Leaderboard".tr,
      //               itemImage: Images.Icon_Dua,
      //             ),
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.kids);
      //               },
      //               itemName: "Kids".tr,
      //               itemImage: Images.Icon_Dua,
      //             ),
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.familymemberlist);
      //               },
      //               itemName: "Family Member".tr,
      //               itemImage: Images.Icon_Dua,
      //             ),
      //
      //             // hadith item ===>
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.hadithBookName);
      //               },
      //               itemName: "hadith".tr,
      //               itemImage: Images.Icon_Hadith,
      //             ),
      //
      //             // allah name item ===>
      //             // ListViewItemWidget(
      //             //   onPressed: () {
      //             //     Get.toNamed(RouteHelper.sifatName);
      //             //   },
      //             //   itemName: "allah_name".tr,
      //             //   itemImage: Images.Icon_Allah_99_name,
      //             // ),
      //
      //             // zakat calculator item ===>
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.zakatCalculator);
      //               },
      //               itemName: "zakat_calculator".tr,
      //               itemImage: Images.Icon_Zakat,
      //             ),
      //
      //             // haram  item ===>
      //             // ListViewItemWidget(
      //             //   onPressed: () {
      //             //     Get.toNamed(RouteHelper.haramIngredientsFood);
      //             //   },
      //             //   itemName: "haram_codes".tr,
      //             //   itemImage: Images.Icon_Haram,
      //             // ),
      //
      //             // donated  item ===>
      //
      //             // if (Get.find<SettingsController>()
      //             //             .mosqueSettingsApiData!
      //             //             .data!
      //             //             .showBannerIcon ==
      //             //         true ||
      //             //     Get.find<SettingsController>()
      //             //             .mosqueSettingsApiData!
      //             //             .data!
      //             //             .showDonationBanner ==
      //             //         true)
      //             //   ListViewItemWidget(
      //             //     onPressed: () {
      //             //       Get.toNamed(
      //             //           RouteHelper.getDonationListPageRoute(
      //             //               "1"));
      //             //     },
      //             //     itemName: "previous_donation".tr,
      //             //     itemImage: Images.Icon_Donation,
      //             //   ),
      //
      //             // more  item ===>
      //             ListViewItemWidget(
      //               onPressed: () {
      //                 Get.toNamed(RouteHelper.settings);
      //               },
      //               itemName: "settings".tr,
      //               itemImage: Images.Icon_app_setting,
      //               iconHeight: 40,
      //             ),
      //           ],
      //         ),
      //       )
      // body start ===>
      body: SingleChildScrollView(
        child: GetBuilder<CategoryListController>(
          builder: (categoryListController) {
            return Column(
              children: [
                GridView.count(
                  primary: false,
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.PADDING_SIZE_DEFAULT,
                    vertical: Dimensions.PADDING_SIZE_DEFAULT,
                  ),
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 10,
                  crossAxisCount: 3,
                  children: [
                    // audio  ===>
                    // if (subscriptionController.isAudioQuranVisible)
                    GridViewItemWidget(
                      onPressed: () {
                        if (subscriptionController.audioQuran == 1) {
                          Get.toNamed(RouteHelper.recters);
                        } else {
                          showDialogBox(context);
                        }
                      },
                      itemName: "audio_quran".tr,
                      itemImage: Images.Iocn_Audio,
                      iconHeight: 40,
                    ),

                    // quibla item ===>
                    // if (subscriptionController.qibla)
                    GridViewItemWidget(
                      onPressed: () {
                        Get.toNamed(RouteHelper.compass);
                      },
                      itemName: "Qibla Direction".tr,
                      itemImage: Images.Icon_Qibla,
                    ),
                    // near by mosque item ===>
                    // if (subscriptionController.Nearby)
                    GridViewItemWidget(
                      onPressed: () {
                        if (subscriptionController.nearbyMasjid == 1) {
                          Get.toNamed(RouteHelper.nearByMosque);
                        } else {
                          showDialogBox(context);
                        }
                      },
                      itemName: "nearby_mosque".tr,
                      itemImage: Images.Icon_near_mosque,
                      iconHeight: 45,
                    ),
                    // if (subscriptionController.leaderboard)
                    GridViewItemWidget1(
                      onPressed: () {
                        Get.toNamed(RouteHelper.leaderboard);
                      },
                      itemName: "leaderboard".tr,
                      itemImage: Images.Award,
                    ),
                    // if (subscriptionController.customLibrary)
                    GridViewItemWidget(
                      onPressed: () {
                        // print('....>>>>>>>> > > . ${subscriptionController.}')
                        if (subscriptionController.customLiabrary == 1) {
                          Get.toNamed(RouteHelper.library);
                        } else {
                          showDialogBox(context);
                        }
                      },
                      itemName: "Custom Library".tr,
                      itemImage: Images.library1,
                      iconHeight: 35,
                    ),
                    // if (subscriptionController.Quran)
                    GridViewItemWidget(
                      onPressed: () {
                        Get.toNamed(RouteHelper.suraList);
                      },
                      itemName: "quran".tr,
                      itemImage: Images.Icon_Quran,
                    ),

                    // dikir item ===>
                    if (subscriptionController.dikir)
                      GridViewItemWidget(
                        onPressed: () {
                          Get.toNamed(RouteHelper.dhikr);
                        },
                        itemName: "dhikir".tr,
                        itemImage: Images.Icon_Dikir,
                      ),
                    // if (subscriptionController.kids &&
                    //         subscriptionController
                    //                 .subscriptionData.value?.plan?.name !=
                    //             "Standard" ||
                    //     subscriptionController
                    //             .subscriptionData.value?.plan?.name !=
                    //         "Premium")
                    //
                    //   GridViewItemWidget1(
                    //     onPressed: () {
                    //       Get.toNamed(RouteHelper.kids);
                    //     },
                    //     itemName: "Kids".tr,
                    //     itemImage: Images.Family_member,
                    //   ),
                    // if (
                    // subscriptionController.kids == true &&
                    //     (subscriptionController.subscriptionData.value?.plan?.name == "Standard" ||
                    //         subscriptionController.subscriptionData.value?.plan?.name == "Premium") &&
                    //     subscriptionController.subscriptionData.value?.status == true
                    // )
                    //   GridViewItemWidget1(
                    //     onPressed: () {
                    //       Get.toNamed(RouteHelper.kids);
                    //     },
                    //     itemName: "Kids".tr,
                    //     itemImage: Images.Family_member,
                    //   ),
                    if (subscriptionController.kids == true &&
                        (subscriptionController
                                    .subscriptionData.value?.plan?.name ==
                                "Family Pack" ||
                            subscriptionController
                                    .subscriptionData.value?.plan?.name ==
                                "Premium"))
                      GridViewItemWidget1(
                        onPressed: () {
                          Get.toNamed(RouteHelper.kids);
                        },
                        itemName: "Kids".tr,
                        itemImage: Images.Family_member,
                        iconHeight: 50,
                      ),

                    // GridViewItemWidget(
                    //   onPressed: () {
                    //     Get.toNamed(RouteHelper.kids);
                    //   },
                    //   itemName: "Kids".tr,
                    //   itemImage: Images.Icon_Dua,
                    // ),
                    if (subscriptionController.familymember == true &&
                        (subscriptionController
                                    .subscriptionData.value?.plan?.name ==
                                "Family Pack" ||
                            subscriptionController
                                    .subscriptionData.value?.plan?.name ==
                                "Premium"))
                      // if (
                      // subscriptionController.familymember == true &&
                      //     subscriptionController.subscriptionData.value?.status == true &&
                      //     (
                      //         subscriptionController.subscriptionData.value?.plan?.name == "Standard" ||
                      //             subscriptionController.subscriptionData.value?.plan?.name == "Premium"
                      //     )
                      // )
                      GridViewItemWidget1(
                        onPressed: () {
                          Get.toNamed(RouteHelper.familymemberlist);
                        },
                        itemName: "Family Member".tr,
                        itemImage: Images.Family_member1,
                        iconHeight: 40,
                      ),
                    // if (
                    // subscriptionController.familymember == true &&
                    // subscriptionController.familymember &&
                    //         subscriptionController
                    //                 .subscriptionData.value?.plan?.name !=
                    //             "Standard" ||
                    //     subscriptionController
                    //             .subscriptionData.value?.plan?.name !=
                    //         "Premium")
                    //   GridViewItemWidget1(
                    //     onPressed: () {
                    //       Get.toNamed(RouteHelper.familymemberlist);
                    //     },
                    //     itemName: "Family Member".tr,
                    //     itemImage: Images.Family_member,
                    //   ),

                    // hadith item ===>
                    // if (subscriptionController.hadith)
                    GridViewItemWidget(
                      onPressed: () {
                        if (subscriptionController.hadithh == 1) {
                          Get.toNamed(RouteHelper.hadithBookName);
                        } else {
                          showDialogBox(context);
                        }
                      },
                      itemName: "hadith".tr,
                      itemImage: Images.Icon_Hadith,
                    ), // dua item ===>
                    // if (subscriptionController.dua)
                    GridViewItemWidget(
                      onPressed: () {
                        if (subscriptionController.duas == 1) {
                          Get.toNamed(RouteHelper.duaCategory);
                        } else {
                          showDialogBox(context);
                        }
                      },
                      itemName: "dua".tr,
                      itemImage: Images.Icon_Dua,
                    ),
                    GridViewItemWidget1(
                      onPressed: () {
                        if (subscriptionController.nearbyRestaurant == 1) {
                          Get.toNamed(RouteHelper.restourent);
                        } else {
                          showDialogBox(context);
                        }
                      },
                      itemName: "Nearby Restaurant".tr,
                      itemImage: Images.restourent,
                      iconHeight: 40,
                    ),
                    // GridViewItemWidget(
                    //   onPressed: () {
                    //     Get.toNamed(RouteHelper.hadithBookName);
                    //   },
                    //   itemName: "hadith".tr,
                    //   itemImage: Images.Icon_Hadith,
                    // ),

                    // allah name  item ===>
                    // GridViewItemWidget(
                    //   onPressed: () {
                    //     Get.toNamed(RouteHelper.sifatName);
                    //   },
                    //   itemName: "allah_name".tr,
                    //   itemImage: Images.Icon_Allah_99_name,
                    // ),

                    // zakat calculator item ===>
                    if (subscriptionController.zakatCalculator)
                      GridViewItemWidget1(
                        onPressed: () {
                          Get.toNamed(RouteHelper.zakatCalculator);
                        },
                        itemName: "zakat_calculator".tr,
                        itemImage: Images.Icon_Calculator1,
                        iconHeight: 35,
                      ),

                    // haram  item ===>
                    // GridViewItemWidget(
                    //   onPressed: () {
                    //     Get.toNamed(RouteHelper.haramIngredientsFood);
                    //   },
                    //   itemName: "haram_codes".tr,
                    //   itemImage: Images.Icon_Haram,
                    // ),

                    if (Get.find<SettingsController>()
                                .mosqueSettingsApiData!
                                .data!
                                .showBannerIcon ==
                            true ||
                        Get.find<SettingsController>()
                                .mosqueSettingsApiData!
                                .data!
                                .showDonationBanner ==
                            true)
                      // GridViewItemWidget(
                      //   onPressed: () {
                      //     Get.toNamed(
                      //         RouteHelper.getDonationListPageRoute("1"));
                      //   },
                      //   itemName: "previous_donation".tr,
                      //   itemImage: Images.Icon_Donation,
                      // ),

                      // Settings  ===>
                      if (subscriptionController.setting)
                        GridViewItemWidget(
                          onPressed: () {
                            Get.toNamed(RouteHelper.settings);
                          },
                          itemName: "settings".tr,
                          itemImage: Images.Icon_app_setting,
                          iconHeight: 35,
                        ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
