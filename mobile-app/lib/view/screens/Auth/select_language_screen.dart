import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controller/localization_controller.dart';
import '../../../data/model/response/language_model.dart';
import '../../../helper/route_helper.dart';
import '../../../theme/app_color.dart';
import '../../../theme/light_theme.dart';
import '../../../util/app_constants.dart';
import '../../../util/dimensions.dart';
import '../../../util/images.dart';
import '../../../util/styles.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Screen height aur width nikaalne ke liye
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: GetBuilder<LocalizationController>(
        builder: (localizationController) {
          return Stack(
            children: [
              // 1. Background Image - Hamesha bottom par fix rahegi
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: 0.4,
                  child: SizedBox(
                    width: double.infinity,
                    child: Image.asset(
                      Images.Background_image,
                      fit: BoxFit.cover, // Ensure it covers the width
                      alignment: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),

              // 2. Main Content
              SafeArea(
                child: Column(
                  children: [
                    // Dynamic spacing: Screen height ka 5% top margin
                    SizedBox(height: screenHeight * 0.05),

                    // Logo Section
                    Center(
                      child: Image.asset(
                        Images.App_Logo,
                        width: MediaQuery.of(context).size.width * 0.7,
                        height: screenHeight * 0.20,
                        fit: BoxFit.contain,
                      ),
                    ),

                    SizedBox(height: screenHeight * 0.04),

                    // Title & Subtitle Section
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.PADDING_SIZE_DEFAULT),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('select_language'.tr,
                                style: robotoBold.copyWith(fontSize: 24)),
                            const SizedBox(height: 4),
                            Text('choose_preferred_language'.tr,
                                style: robotoRegular.copyWith(
                                    color: Theme.of(context).disabledColor,
                                    fontSize: Dimensions.FONT_SIZE_DEFAULT)),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: Dimensions.PADDING_SIZE_LARGE),

                    // Language List - Expanded taaki scrollable ho
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.PADDING_SIZE_DEFAULT),
                        itemCount: localizationController.languages.length,
                        itemBuilder: (context, index) {
                          LanguageModel languageModel =
                              localizationController.languages[index];
                          bool isSelected =
                              localizationController.selectedIndex == index;

                          return GestureDetector(
                            onTap: () {
                              localizationController.setLanguage(
                                Locale(
                                  AppConstants.languages[index].languageCode!,
                                  AppConstants.languages[index].countryCode,
                                ),
                                index,
                              );
                              localizationController.setSelectIndex(index);
                            },
                            child: Container(
                              margin: const EdgeInsets.only(
                                  bottom: Dimensions.PADDING_SIZE_DEFAULT),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: isSelected
                                          ? AppColor.secondary
                                          : Theme.of(context)
                                              .dividerColor
                                              .withOpacity(0.3),
                                      width: isSelected ? 1.5 : 1),
                                  boxShadow: [
                                    BoxShadow(
                                        color: Colors.black.withOpacity(0.03),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4))
                                  ]),
                              child: Row(
                                children: [
                                  // Custom Radio Style
                                  Icon(
                                    isSelected
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_off,
                                    color: isSelected
                                        ? AppColor.secondary
                                        : Theme.of(context).disabledColor,
                                    size: 25,
                                  ),

                                  const SizedBox(width: 15),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(languageModel.languageName!,
                                            style: robotoMedium.copyWith(
                                                fontSize: Dimensions
                                                    .FONT_SIZE_LARGE)),
                                        if (languageModel.subtitle != null) ...[
                                          Text(languageModel.subtitle!,
                                              style: robotoRegular.copyWith(
                                                  color: Theme.of(context)
                                                      .disabledColor,
                                                  fontSize: Dimensions
                                                      .FONT_SIZE_SMALL)),
                                        ]
                                      ],
                                    ),
                                  ),

                                  // Right Side Icons
                                  if (isSelected)
                                    const Icon(Icons.check_circle,
                                        color: AppColor.secondary)
                                  else if (languageModel.languageCode == 'hi')
                                    Icon(Icons.translate,
                                        color: Colors.grey.shade400)
                                  else if (languageModel.languageCode == 'ur')
                                    Icon(Icons.menu_book,
                                        color: Colors.grey.shade400)
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Continue Button
                    Padding(
                      padding:
                          const EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
                      child: SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () =>
                              Get.offAllNamed(RouteHelper.mobilenumber),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.secondary,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 2,
                          ),
                          child: Text('continue'.tr,
                              style: robotoBold.copyWith(
                                  color: Colors.white,
                                  fontSize: Dimensions.FONT_SIZE_LARGE)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
