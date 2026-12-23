

import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../controller/dua_controller.dart';
import '../../../controller/quran_settings_controller.dart';
import '../../../data/model/response/dua_list_model.dart';
import '../../../shimmer/all_shimmer_loder.dart';
import '../../../util/dimensions.dart';
import '../../../util/images.dart';
import '../../../util/styles.dart';
import '../../base/custom_app_bar.dart';
import 'duascreen_dawnload.dart';

class CachedDuaListWidgets extends StatefulWidget {
  const CachedDuaListWidgets({super.key});

  @override
  State<CachedDuaListWidgets> createState() => _CachedDuaListWidgetsState();
}

class _CachedDuaListWidgetsState extends State<CachedDuaListWidgets> {
  DuaListModel? cachedDuaList;

  @override
  void initState() {
    super.initState();
    loadCachedDuaList();
  }

  Future<void> loadCachedDuaList() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('dua_list_cache');

    if (jsonString != null) {
      try {
        final jsonMap = json.decode(jsonString);
        setState(() {
          cachedDuaList = DuaListModel.fromJson(jsonMap);
        });
      } catch (e) {
        print("❌ Failed to load cached duas: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (cachedDuaList == null) {
      return Scaffold(
          appBar: CustomAppBar(
            title: "Downloads",
            isBackButtonExist: true,
          ),
          body: const Center(child: Text("No cached duas found.")));
    }

    final duas = cachedDuaList?.data ?? [];

    return Scaffold(
      appBar: CustomAppBar(
        title: "Downloads",
        isBackButtonExist: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: duas.isEmpty
              ? const Center(child: Text("No downloads found."))
              : ListView.builder(
            shrinkWrap: true,
            primary: false,
            itemCount: duas.length,
            padding: EdgeInsets.symmetric(
                horizontal: Dimensions.PADDING_SIZE_EXTRA_SMALL),
            itemBuilder: (context, index) {
              final dua = duas[index];

              return GestureDetector(
                onTap: () {
                  // final duaController = Get.find<DuaController>();

                  // 🔁 Set cached data to the controller before navigating
                  // duaController.duaDetailApiData = dua;

                  // Navigate to DuasViewScreen
                  Get.to(() => const Duacreen(appBackButton: true));

                },

                child: Card(
                  clipBehavior: Clip.antiAlias,
                  color: Theme
                      .of(context)
                      .cardColor,
                  shadowColor: Get.isDarkMode
                      ? Colors.grey[800]!
                      : Colors.grey[200]!,
                  child: ListTile(
                    contentPadding: EdgeInsetsDirectional.symmetric(
                        horizontal: Dimensions.PADDING_SIZE_DEFAULT),
                    title: Text(
                      dua.enShortName ?? 'No Title',
                      style: robotoMedium.copyWith(
                          fontSize: Dimensions.FONT_SIZE_LARGE),
                    ),
                    subtitle: Text(
                      dua.arShortName ?? '',
                      style: GoogleFonts.getFont(
                        Get
                            .find<SettingsController>()
                            .selectedFont
                            .value,
                        fontSize: Get
                            .find<SettingsController>()
                            .arabicFontSize
                            .value,
                        color: Theme
                            .of(context)
                            .textTheme
                            .bodyLarge!
                            .color,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}




