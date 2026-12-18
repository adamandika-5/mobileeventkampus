import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryTeal = Color(0xFF0F766E);
  static const Color primaryTealDark = Color(0xFF14B8A6);
  static const Color accentTeal = Color(0xFF99F6E4);

  // Light Mode
  static const Color lightBgTop = Color(0xFFE6F4F1);
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightCardBg = Color(0xFFFFFFFF);
  static const Color lightFieldBg = Color(0xFFF8FAFC);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);

  // Dark Mode
  static const Color darkBgTop = Color(0xFF0B1F24);
  static const Color darkBackground = Color(0xFF111827);
  static const Color darkSurface = Color(0xFF1F2937);
  static const Color darkCardBg = Color(0xFF102A30);
  static const Color darkFieldBg = Color(0xFF173840);
  static const Color darkBorder = Color(0xFF234E58);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // Status Colors
  static const Color success = Color(0xFF059669);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primaryTeal,
      scaffoldBackgroundColor: AppColors.lightBgTop,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryTeal,
        secondary: AppColors.primaryTealDark,
        surface: AppColors.lightCardBg,
        onSurface: AppColors.lightTextPrimary,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.primaryTealDark,
      scaffoldBackgroundColor: AppColors.darkBgTop,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryTealDark,
        secondary: AppColors.primaryTeal,
        surface: AppColors.darkCardBg,
        onSurface: AppColors.darkTextPrimary,
      ),
    );
  }
}