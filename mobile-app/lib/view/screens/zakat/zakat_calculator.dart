// ignore_for_file: non_constant_identifier_names, deprecated_member_use, unnecessary_null_comparison

import 'package:deenverse/controller/quran_settings_controller.dart';
import 'package:deenverse/helper/route_helper.dart';
import 'package:deenverse/util/images.dart';
import 'package:deenverse/view/base/custom_app_bar.dart';
import 'package:deenverse/view/screens/zakat/item_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../controller/zakat_calculator_controller.dart';
import '../../../util/dimensions.dart';
import '../../../util/styles.dart';

class ZakatCalculator extends StatefulWidget {
  final bool appBackButton;
  const ZakatCalculator({super.key, required this.appBackButton});

  @override
  State<ZakatCalculator> createState() => _ZakatCalculatorState();
}

class _ZakatCalculatorState extends State<ZakatCalculator> {
  @override
  Widget build(BuildContext context) {
    Get.find<SettingsController>().fetchMosqueSettingsData();
    return Scaffold(
      backgroundColor:
          Get.isDarkMode ? const Color(0xFF1A1A1A) : const Color(0xFFF8F9FA),

      // Improved AppBar
      appBar: CustomAppBar(
        title: "zakat_calculator".tr,
        isBackButtonExist: widget.appBackButton == true ? true : false,
        // elevation: 0,
        // backgroundColor: Get.isDarkMode
        //     ? const Color(0xFF2D2D2D)
        //     : Colors.white,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).primaryColor.withOpacity(0.1),
            ),
            child: IconButton(
              onPressed: () {
                Get.toNamed(RouteHelper.zakatDetaile);
              },
              icon: SvgPicture.asset(
                Images.Icon_Details,
                color: Colors.white,
                height: 24,
              ),
            ),
          )
        ],
      ),

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: GetBuilder<ZakatCalculatorController>(
          init: ZakatCalculatorController(),
          initState: (_) {},
          builder: (zakatCalculatorController) {
            return Form(
              key: zakatCalculatorController.zakatCalculatorformkey,
              child: Column(
                children: [
                  // Header Card with Islamic Pattern
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Theme.of(context).primaryColor,
                          Theme.of(context).primaryColor.withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color:
                              Theme.of(context).primaryColor.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.calculate_outlined,
                          size: 48,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Calculate Your Zakat",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Fulfill your religious obligation with ease",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withOpacity(0.9),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  // What I Own Section
                  _buildSection(
                    context: context,
                    title: "what_i_own".tr,
                    icon: Icons.account_balance_wallet_outlined,
                    color: Colors.green,
                    child: Column(
                      children: [
                        _buildSubSection(
                          context: context,
                          title: "my_cash".tr,
                          subtitle: "enter_the_amount_of_cash_you_have".tr,
                          children: [
                            ItemField(
                              fieldName: "cash_in_bank_accounts".tr,
                              controllerValue:
                                  zakatCalculatorController.own_bank_cash,
                            ),
                            const SizedBox(height: 12),
                            ItemField(
                              fieldName: "cash_in_hand".tr,
                              controllerValue:
                                  zakatCalculatorController.own_cash,
                            ),
                          ],
                        ),

                        // _buildSubSection(
                        //   context: context,
                        //   title: "money_owed_to_me".tr,
                        //   subtitle: "if_you_have_lent_money_to_someone_and_are_confident_it_will_be_repaid".tr,
                        //   children: [
                        //     ItemField(
                        //       fieldName: "loan".tr,
                        //       controllerValue: zakatCalculatorController.own_loan,
                        //     ),
                        //     const SizedBox(height: 12),
                        //     ItemField(
                        //       fieldName: "money_expected_from_a_sale".tr,
                        //       controllerValue: zakatCalculatorController.own_money_expected,
                        //     ),
                        //   ],
                        // ),

                        _buildSubSection(
                          context: context,
                          title: "my_gold_and_silver".tr,
                          subtitle:
                              "if_you_are_not_sure_how_much_your_gold_and_silver"
                                  .tr,
                          children: [
                            ItemField(
                              fieldName: "gold".tr,
                              controllerValue:
                                  zakatCalculatorController.own_gold,
                            ),
                            const SizedBox(height: 12),
                            ItemField(
                              fieldName: "silver".tr,
                              controllerValue:
                                  zakatCalculatorController.own_silver,
                            ),
                          ],
                        ),

                        // _buildSubSection(
                        //   context: context,
                        //   title: "my_shares".tr,
                        //   subtitle: "if_you_own_stocks_and_shares_zakat_is_due_on_them".tr,
                        //   children: [
                        //     ItemField(
                        //       fieldName: "sharesbought_exclusively_to_resell_for_capital_gain".tr,
                        //       controllerValue: zakatCalculatorController.own_shares_bought_exclusively,
                        //     ),
                        //     const SizedBox(height: 12),
                        //     ItemField(
                        //       fieldName: "shares_bought_for_any_other_reason".tr,
                        //       controllerValue: zakatCalculatorController.own_shares_bought,
                        //     ),
                        //   ],
                        // ),
                        //
                        // _buildSubSection(
                        //   context: context,
                        //   title: "my_pensions".tr,
                        //   subtitle: "if_you_have_a_defined_contribution_pension_scheme".tr,
                        //   children: [
                        //     ItemField(
                        //       fieldName: "amount_of_pension".tr,
                        //       controllerValue: zakatCalculatorController.own_pension,
                        //     ),
                        //   ],
                        // ),
                        //
                        // _buildSubSection(
                        //   context: context,
                        //   title: "my_ISAs_junior_ISAs_and_child_trust_funds".tr,
                        //   subtitle: "zakat_is_payable_on_ISAs_and_Child_Trust_Funds".tr,
                        //   children: [
                        //     ItemField(
                        //       fieldName: "stocks_and_shares_ISA_CTF".tr,
                        //       controllerValue: zakatCalculatorController.own_stocks,
                        //     ),
                        //     const SizedBox(height: 12),
                        //     ItemField(
                        //       fieldName: "cash_ISA".tr,
                        //       controllerValue: zakatCalculatorController.own_cash_isa,
                        //     ),
                        //   ],
                        // ),

                        // _buildSubSection(
                        //   context: context,
                        //   title: "my_crypto".tr,
                        //   subtitle: "enter_the_value_of_any_cryptocurrencies_you_own_in_pounds".tr,
                        //   children: [
                        //     ItemField(
                        //       fieldName: "cryptocurrency_value".tr,
                        //       controllerValue: zakatCalculatorController.own_cryptocurrency,
                        //     ),
                        //   ],
                        // ),
                        //
                        // _buildSubSection(
                        //   context: context,
                        //   title: "my_business_assets".tr,
                        //   subtitle: "business_assets_include_cash".tr,
                        //   children: [
                        //     ItemField(
                        //       fieldName: "business_cash".tr,
                        //       controllerValue: zakatCalculatorController.own_business_cash,
                        //     ),
                        //     const SizedBox(height: 12),
                        //     ItemField(
                        //       fieldName: "business_receivables".tr,
                        //       controllerValue: zakatCalculatorController.own_business_receivables,
                        //     ),
                        //     const SizedBox(height: 12),
                        //     ItemField(
                        //       fieldName: "business_stock".tr,
                        //       controllerValue: zakatCalculatorController.own_business_stock,
                        //     ),
                        //   ],
                        // ),
                      ],
                    ),
                  ),

                  // What I Owe Section
                  _buildSection(
                    context: context,
                    title: "money_i_owe".tr,
                    icon: Icons.credit_card_outlined,
                    color: Colors.orange,
                    child: Column(
                      children: [
                        Text(
                          "for_long_term_debts".tr,
                          style: robotoMedium.copyWith(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .color!
                                .withOpacity(0.7),
                          ),
                          textAlign: TextAlign.justify,
                        ),
                        const SizedBox(height: 16),
                        ItemField(
                          fieldName: "mortgage".tr,
                          controllerValue:
                              zakatCalculatorController.owe_mortgage,
                        ),
                        const SizedBox(height: 12),
                        ItemField(
                          fieldName: "utility_bills".tr,
                          controllerValue:
                              zakatCalculatorController.owe_utility_bills,
                        ),
                        const SizedBox(height: 12),
                        ItemField(
                          fieldName: "personal_loans".tr,
                          controllerValue:
                              zakatCalculatorController.owe_personal_loans,
                        ),
                        const SizedBox(height: 12),
                        ItemField(
                          fieldName: "overdraft".tr,
                          controllerValue:
                              zakatCalculatorController.owe_overdraft,
                        ),
                        const SizedBox(height: 12),
                        ItemField(
                          fieldName: "credit_card".tr,
                          controllerValue:
                              zakatCalculatorController.owe_credit_card,
                        ),
                        const SizedBox(height: 12),
                        ItemField(
                          fieldName: "business_liabilities".tr,
                          controllerValue:
                              zakatCalculatorController.owe_business_libilities,
                        ),
                      ],
                    ),
                  ),

                  // Results Section
                  _buildSection(
                    context: context,
                    title: "all_done".tr,
                    icon: Icons.calculate,
                    color: Theme.of(context).primaryColor,
                    child: Column(
                      children: [
                        // Summary Cards
                        // Row(
                        //   children: [
                        //     Expanded(
                        //       child: _buildSummaryCard(
                        //         context: context,
                        //         title: "what_i_have".tr,
                        //         controller: zakatCalculatorController.totalOwn,
                        //         color: Colors.green,
                        //         icon: Icons.trending_up,
                        //       ),
                        //     ),
                        //     const SizedBox(width: 12),
                        //     Expanded(
                        //       child: _buildSummaryCard(
                        //         context: context,
                        //         title: "what_i_owe".tr,
                        //         controller: zakatCalculatorController.totalOwe,
                        //         color: Colors.orange,
                        //         icon: Icons.trending_down,
                        //       ),
                        //     ),
                        //   ],
                        // ),
                        const SizedBox(height: 16),

                        // Row(
                        //   children: [
                        //     Expanded(
                        //       child: _buildSummaryCard(
                        //         context: context,
                        //         title: "is_equal_to".tr,
                        //         controller: zakatCalculatorController.equal,
                        //         color: Colors.blue,
                        //         icon: Icons.account_balance,
                        //       ),
                        //     ),
                        //     const SizedBox(width: 12),
                        //     Expanded(
                        //       child: _buildSummaryCard(
                        //         context: context,
                        //         title: "todays_nisab".tr,
                        //         controller: Get.find<SettingsController>()
                        //             .mosqueSettingsApiData!
                        //             .data!
                        //             .automaticPayerTime ==
                        //             true
                        //             ? zakatCalculatorController.totalNisab
                        //             : zakatCalculatorController.isApiNisabExist,
                        //         color: Colors.purple,
                        //         icon: Icons.flag,
                        //         readOnly: zakatCalculatorController.isApiNisabExist.text == "" ? false : true,
                        //         onSaved: (value) {
                        //           zakatCalculatorController.nisab = value!;
                        //         },
                        //         validator: (value) {
                        //           return zakatCalculatorController.validateTotalNisab(value!);
                        //         },
                        //       ),
                        //     ),
                        //   ],
                        // ),
                        const SizedBox(height: 24),

                        // Final Zakat Amount
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Theme.of(context).primaryColor.withOpacity(0.1),
                                Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Theme.of(context)
                                  .primaryColor
                                  .withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.mosque,
                                size: 32,
                                color: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "my_zakat_is".tr,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                readOnly: true,
                                keyboardType: TextInputType.none,
                                controller:
                                    zakatCalculatorController.totalZakat,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                ),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "0.00",
                                  hintStyle: TextStyle(
                                    color: Theme.of(context)
                                        .primaryColor
                                        .withOpacity(0.5),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Calculate Button
                        Container(
                          width: double.infinity,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Theme.of(context).primaryColor,
                                Theme.of(context).primaryColor.withOpacity(0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              final isValidForm = zakatCalculatorController
                                  .zakatCalculatorformkey.currentState!
                                  .validate();
                              if (isValidForm) {
                                zakatCalculatorController.getTotalOwn();
                                zakatCalculatorController.getTotalOwe();
                                zakatCalculatorController.getEqual();
                                zakatCalculatorController.getZakat();
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.calculate,
                                  color: Colors.white,
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "click_for_result".tr,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Get.isDarkMode ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Section Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Section Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildSubSection({
    required BuildContext context,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            Get.isDarkMode ? const Color(0xFF1A1A1A) : const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: robotoMedium.copyWith(
              fontSize: Dimensions.FONT_SIZE_LARGE,
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: robotoMedium.copyWith(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium!
                  .color!
                  .withOpacity(0.7),
            ),
            textAlign: TextAlign.justify,
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required BuildContext context,
    required String title,
    required TextEditingController controller,
    required Color color,
    required IconData icon,
    bool readOnly = true,
    Function(String?)? onSaved,
    String? Function(String?)? validator,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            readOnly: readOnly,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: "0.00",
              hintStyle: TextStyle(
                color: color.withOpacity(0.5),
              ),
            ),
            onSaved: onSaved,
            validator: validator,
          ),
        ],
      ),
    );
  }
}
