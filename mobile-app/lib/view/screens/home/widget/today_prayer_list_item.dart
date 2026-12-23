// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../../helper/route_helper.dart';
import '../../../../util/dimensions.dart';
import '../../../../util/styles.dart';


class TodaysprayerWidget extends StatelessWidget {
  final String iconImage;
  final String prayerName;
  final String adhan;
  final String jamah;
  final bool? isSunrise;
  final String? sunriseStart;
  final bool? isPrayerpackage;

  const TodaysprayerWidget({
    super.key,
    required this.iconImage,
    required this.prayerName,
    required this.adhan,
    required this.jamah,
    this.isSunrise,
    this.sunriseStart,
    this.isPrayerpackage,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap:(){
          // Get.toNamed(RouteHelper
          //   .recters);
          },
        child: Container(
          padding:  EdgeInsets.symmetric(
              vertical: Dimensions.PADDING_SIZE_DEFAULT),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(Dimensions.RADIUS_DEFAULT),
            boxShadow: [
              BoxShadow(
                  color: Get.isDarkMode ? Colors.grey[850]! : Colors.grey[200]!,
                  spreadRadius: 1,
                  blurRadius: 5)
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SizedBox(width: Dimensions.PADDING_SIZE_SMALL),
                  // Item icon
                  Row(
                    children: [
                      Image.asset(
                        iconImage,
                        height: 24,
                        fit: BoxFit.cover,
                        // color: Theme.of(context).primaryColor,
                      ),

                      const SizedBox(width: Dimensions.PADDING_SIZE_EXTRA_SMALL),
                      // Prayer name
                      Text(
                        prayerName,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: robotoRegular.copyWith(
                          // color: Theme.of(context).primaryColor,
                          fontSize: Dimensions.FONT_SIZE_DEFAULT,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                      // ),
                    ],
                  ),

                  const Spacer(),
                  Text(
                    isSunrise == true ? sunriseStart! : adhan,
                    overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(),
                  ),
                  const SizedBox(width: Dimensions.PADDING_SIZE_SMALL),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
