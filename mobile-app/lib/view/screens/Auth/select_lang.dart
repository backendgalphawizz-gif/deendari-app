import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controller/localization_controller.dart';
import '../../../data/model/response/language_model.dart';
import '../../../util/app_constants.dart';
import '../../../util/dimensions.dart';
import '../../../util/images.dart';
import '../../../util/styles.dart';

class LanguageSelectionScreen1 extends StatelessWidget {
  const LanguageSelectionScreen1({super.key});

  // Map to assign unique icons per language (customize as needed)
  IconData _getLanguageIcon(String? languageCode) {
    switch (languageCode) {
      case 'en':
        return Icons.check_circle_outline;
      case 'hi':
        return Icons.translate;
      case 'ur':
        return Icons.menu_book_outlined;
      default:
        return Icons.language;
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryGreen = const Color(0xFF1B5E20);
    final lightGreen = const Color(0xFF2E7D32);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Background mosque / decorative image (faint)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Opacity(
              opacity: 0.08,
              child: Image.asset(
                Images.Background_image,
                fit: BoxFit.cover,
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 36),

                // ── App Logo ──
                Center(
                  child: Image.asset(
                    Images.App_Logo,
                    width: MediaQuery.of(context).size.width * 0.7,
                    height: 180,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 68),

                // ── Title & Subtitle ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Select Language".tr,
                        style: robotoBold.copyWith(
                          fontSize: 26,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Choose your preferred language".tr,
                        style: robotoRegular.copyWith(
                          fontSize: 14,
                          color: Theme.of(context).disabledColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Language List ──
                Expanded(
                  child: GetBuilder<LocalizationController>(
                    builder: (localizationController) {
                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: localizationController.languages.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final LanguageModel languageModel =
                              localizationController.languages[index];
                          final bool isSelected =
                              localizationController.selectedIndex == index;
                          final iconData = _getLanguageIcon(
                              AppConstants.languages[index].languageCode);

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
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primaryGreen.withValues(alpha: 0.06)
                                    : Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? primaryGreen
                                      : Theme.of(context)
                                          .disabledColor
                                          .withValues(alpha: 0.25),
                                  width: isSelected ? 1.8 : 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  // ── Radio Button ──
                                  Container(
                                    height: 22,
                                    width: 22,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected
                                            ? primaryGreen
                                            : Theme.of(context).disabledColor,
                                        width: 2,
                                      ),
                                      color: isSelected
                                          ? primaryGreen
                                          : Colors.transparent,
                                    ),
                                    child: isSelected
                                        ? const Icon(Icons.check,
                                            size: 14, color: Colors.white)
                                        : null,
                                  ),
                                  const SizedBox(width: 14),

                                  // ── Language Name + Subtitle ──
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          languageModel.languageName!,
                                          style: robotoMedium.copyWith(
                                            fontSize: 16,
                                            color: isSelected
                                                ? primaryGreen
                                                : Theme.of(context)
                                                    .textTheme
                                                    .bodyLarge
                                                    ?.color,
                                          ),
                                        ),
                                        if (languageModel.subtitle != null)
                                          Text(
                                            languageModel.subtitle!,
                                            style: robotoRegular.copyWith(
                                              fontSize: 12,
                                              color: Theme.of(context)
                                                  .disabledColor,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),

                                  // ── Right Icon ──
                                  Icon(
                                    iconData,
                                    size: 22,
                                    color: isSelected
                                        ? primaryGreen
                                        : Theme.of(context).disabledColor,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                // ── Continue Button ──
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        "Continue".tr,
                        style: robotoBold.copyWith(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
