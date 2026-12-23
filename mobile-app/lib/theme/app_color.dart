import 'package:flutter/material.dart';

/// Centralized color constants used by both light and dark themes.
/// This consolidates duplicated AppColor definitions.
class AppColor {
  // Base material swatch value used by ThemeData.primarySwatch.
  static const int primarySwatchValue = 0xFF232f3e;

  static const MaterialColor primarySwatchValueColor = MaterialColor(
    primarySwatchValue,
    <int, Color>{
      50: Color(primarySwatchValue),
      100: Color(primarySwatchValue),
      200: Color(primarySwatchValue),
      300: Color(primarySwatchValue),
      400: Color(primarySwatchValue),
      500: Color(primarySwatchValue),
      600: Color(primarySwatchValue),
      700: Color(primarySwatchValue),
      800: Color(primarySwatchValue),
      900: Color(primarySwatchValue),
    },
  );

  // Common colors
  static const Color primary = Color(0xFF1A5D2B);
  static const Color secondary = Color(0xFF1A5D2B);
  static const Color border = Color(0xFFF1F5F9);

  // Dark theme specific (kept for compatibility)
  static const Color textPrimary = Color(0xFF222F36);
  static const Color grey = Color(0xFF99A5B5);
  static const Color secondaryIcon = Color(0xFF184c57);
  static const Color grey2 = Color(0xFF6A7481);
  static const Color textGray = Color(0xFF616A70);
  static const Color yellow = Color(0xFFD1C598);
}
