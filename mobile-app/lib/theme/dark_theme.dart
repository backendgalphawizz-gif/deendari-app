// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:deenverse/theme/app_color.dart';

ThemeData dark = ThemeData(
  useMaterial3: false,
  fontFamily: 'Roboto',
  primaryColor: AppColor.primary,
  scaffoldBackgroundColor: const Color(0xFF1f1f1f),
  disabledColor: const Color(0xFF6f7275),
  brightness: Brightness.dark,
  hintColor: const Color(0xFFbebebe),
  cardColor: Colors.black,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFFAF8209),
    brightness: Brightness.dark,
    primary: const Color(0xFFAF8209),
    error: const Color(0xFFE84D4F),
  ),
  primarySwatch: AppColor.primarySwatchValueColor,
);
