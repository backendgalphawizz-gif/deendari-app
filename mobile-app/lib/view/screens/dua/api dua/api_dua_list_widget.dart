import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:deenverse/controller/dua_controller.dart';
import 'package:deenverse/controller/quran_settings_controller.dart';
import 'package:deenverse/helper/route_helper.dart';
import 'package:deenverse/shimmer/all_shimmer_loder.dart';
import 'package:deenverse/util/dimensions.dart';
import 'package:deenverse/util/styles.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:deenverse/view/base/custom_snackbar.dart';

class ApiDuaListWidgets extends StatelessWidget {
  const ApiDuaListWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DuaController>(
      builder: (duaListController) {
        return duaListController.isDuaListLoading.value ||
                duaListController.duaApiData == null
            ? const Center(
                child: DhuaShimmer(),
              )
            : duaListController.duaApiData!.data!.isEmpty
                ? Center(
                    child: Text(
                      "no_data_found".tr,
                      style: robotoMedium.copyWith(
                          fontSize: Dimensions.FONT_SIZE_LARGE),
                    ),
                  )
                : SingleChildScrollView(
                    child: ListView.builder(
                      primary: false,
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.PADDING_SIZE_EXTRA_SMALL),
                      itemCount: duaListController.duaApiData!.data!.length,
                      itemBuilder: (context, index) {
                        var apiData =
                            duaListController.duaApiData!.data![index];
                        return GestureDetector(
                          onTap: () {
                            var duaDetailsController =
                                Get.find<DuaController>();
                            duaDetailsController.fetchDuaDetailsData(
                                duaId: apiData.id.toString());

                            Get.toNamed(RouteHelper.duaView);
                          },
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            color: Theme.of(context).cardColor,
                            shadowColor: Get.isDarkMode
                                ? Colors.grey[800]!
                                : Colors.grey[200]!,
                            child: ListTile(
                              contentPadding:
                                  const EdgeInsetsDirectional.symmetric(
                                horizontal: Dimensions.PADDING_SIZE_DEFAULT,
                              ),
                              title: Text(
                                apiData.enShortName.toString(),
                                style: robotoMedium.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_LARGE),
                              ),
                              subtitle: Text(
                                apiData.arShortName.toString(),
                                style: GoogleFonts.getFont(
                                  Get.find<SettingsController>()
                                      .selectedFont
                                      .value,
                                  fontSize: Get.find<SettingsController>()
                                      .arabicFontSize
                                      .value,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .color,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                    Icons.download_for_offline_rounded,
                                    color: Colors.teal),
                                onPressed: () async {
                                  final duaController =
                                      Get.find<DuaController>();
                                  await duaController.fetchDuaDetailsData(
                                      duaId: apiData.id.toString());

                                  // ✅ Cache it to SharedPreferences
                                  final detailData =
                                      duaController.duaDetailApiData;
                                  if (detailData != null) {
                                    final prefs =
                                        await SharedPreferences.getInstance();
                                    final cacheKey =
                                        'dua_details_${apiData.id}';
                                    await prefs.setString(cacheKey,
                                        detailData.toJson().toString());

                                    showCustomSnackBarWithTitle('Downloaded',
                                        'Dua saved for offline use.',
                                        isError: false);
                                  }
                                },
                              ),
                            ),

                            // child: ListTile(
                            //   contentPadding:
                            //       const EdgeInsetsDirectional.symmetric(
                            //           horizontal:
                            //               Dimensions.PADDING_SIZE_DEFAULT),
                            //   title: Text(
                            //     apiData.enShortName.toString(),
                            //     style: robotoMedium.copyWith(
                            //         fontSize: Dimensions.FONT_SIZE_LARGE),
                            //   ),
                            //   subtitle: Text(
                            //     apiData.arShortName.toString(),
                            //     style: GoogleFonts.getFont(
                            //       Get.find<SettingsController>()
                            //           .selectedFont
                            //           .value,
                            //       fontSize: Get.find<SettingsController>()
                            //           .arabicFontSize
                            //           .value,
                            //       color: Theme.of(context)
                            //           .textTheme
                            //           .bodyLarge!
                            //           .color,
                            //     ),
                            //   ),
                            // ),
                          ),
                        );
                      },
                    ),
                  );
      },
    );
  }
}
