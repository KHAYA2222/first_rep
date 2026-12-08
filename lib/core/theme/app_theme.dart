import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFF101510);
  static const accent = Color(0xFFB7F56A);
  static const heroCard = Color(0xFF1D291B);
  static const card = Color(0xFF1A211A);
  static const tile = Color(0xFF252D24);
  static const holidayCard = Color(0xFF25291D);
  static const skin = Color(0xFFE8B58B);
  static const metal = Color(0xFF5B665A);
  static const cushion = Color(0xFF39433A);
}

abstract final class AppTheme {
  static final dark = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.dark,
    ),
    useMaterial3: true,
  );
}
