import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.brightPurple,
        onPrimary: Colors.white,
        secondary: AppColors.lightPurple,
        onSecondary: AppColors.darkPurple,
        tertiary: AppColors.lightPink,
        onTertiary: AppColors.darkPurple,
        error: Colors.red,
        onError: Colors.white,
        surface: AppColors.lightPink,
        onSurface: AppColors.darkPurple,
        surfaceContainerHighest: Colors.white,
        primaryContainer: AppColors.lightPurple,
        onPrimaryContainer: AppColors.darkPurple,
      ),
      scaffoldBackgroundColor: AppColors.lightPink,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brightPurple,
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.brightPurple.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.brightPurple.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.brightPurple, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightPurple,
        labelStyle: const TextStyle(color: AppColors.darkPurple),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}

