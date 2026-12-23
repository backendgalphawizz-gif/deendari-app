// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:deenverse/theme/app_color.dart';

ThemeData light = ThemeData(
  useMaterial3: false,
  fontFamily: 'Roboto',
  primaryColor: AppColor.primary,
  scaffoldBackgroundColor: const Color(0xFFfafafa),
  disabledColor: const Color(0xFFA0A4A8),
  brightness: Brightness.light,
  hintColor: const Color(0xFF9F9F9F),
  cardColor: Colors.white,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF232f3e),
    brightness: Brightness.light,
    primary: const Color(0xFF232f3e),
    error: const Color(0xFFE84D4F),
  ),
  primarySwatch: AppColor.primarySwatchValueColor,
);
