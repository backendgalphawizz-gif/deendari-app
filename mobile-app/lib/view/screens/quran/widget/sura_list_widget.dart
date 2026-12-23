// ignore_for_file: deprecated_member_use

import 'package:deenverse/controller/quran_controller.dart';
import 'package:deenverse/controller/quran_settings_controller.dart';
import 'package:deenverse/helper/route_helper.dart';
import 'package:deenverse/shimmer/all_shimmer_loder.dart';
import 'package:deenverse/util/dimensions.dart';
import 'package:deenverse/util/images.dart';
import 'package:deenverse/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class SuraListWidget extends StatefulWidget {
  const SuraListWidget({super.key});

  @override
  State<SuraListWidget> createState() => _SuraListWidgetState();
}

class _SuraListWidgetState extends State<SuraListWidget> {
  final QuranController quranController = Get.find<QuranController>();

  @override
  void initState() {
    super.initState();
    quranController.fetchSuraListData();
  }

  Future<void> _refreshSuraList() async {
    await quranController.fetchSuraListData();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<QuranController>(
      builder: (quranController) {
        return quranController.isSuraListLoading.value ||
                quranController.suraListApiData == null
            ? const Center(child: QuranListShimmer())
            : RefreshIndicator(
                onRefresh: _refreshSuraList,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: Dimensions.PADDING_SIZE_SMALL),
                  itemCount: quranController.suraListApiData!.data!.length,
                  itemBuilder: (context, index) {
                    var apiData = quranController.suraListApiData!.data![index];
                    return GestureDetector(
                      onTap: () {
                        quranController.suraNumber = apiData.id;
                        quranController.fetchSuraDetaileData(
                            suraId: apiData.id.toString());
                        Get.toNamed(RouteHelper.suraDetaile, arguments: 0);
                      },
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        color: Theme.of(context).cardColor,
                        shadowColor: Get.isDarkMode
                            ? Colors.grey[800]!
                            : Colors.grey[200]!,
                        child: ListTile(
                          contentPadding: const EdgeInsetsDirectional.only(
                            start: Dimensions.PADDING_SIZE_EXTRA_SMALL,
                            end: Dimensions.PADDING_SIZE_SMALL,
                          ),
                          leading: Stack(
                            alignment: Alignment.center,
                            children: [
                              SvgPicture.asset(
                                Images.Icon_Star,
                                height: 50,
                                fit: BoxFit.fill,
                                color: Theme.of(context).primaryColor,
                              ),
                              Text(
                                apiData.serialNumber.toString(),
                                style: robotoMedium.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_SMALL,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .color,
                                ),
                              ),
                            ],
                          ),
                          title: Obx(
                            () => Text(
                              apiData.translateName.toString(),
                              style: robotoMedium.copyWith(
                                fontSize: Get.find<SettingsController>()
                                    .translateFontSize
                                    .value,
                              ),
                            ),
                          ),
                          subtitle: Obx(
                            () => Text(
                              "${apiData.versesTranslateName}: ${apiData.versesCount}",
                              style: robotoMedium.copyWith(
                                fontSize: Get.find<SettingsController>()
                                        .translateFontSize
                                        .value -
                                    3,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge!
                                    .color,
                              ),
                            ),
                          ),
                          trailing: Obx(
                            () => Text(
                              apiData.arabicName.toString(),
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
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
      },
    );
  }
}
