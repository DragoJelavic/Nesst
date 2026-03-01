import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accent,
        secondary: AppColors.faithGold,
        surface: AppColors.card,
        error: AppColors.pulse,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.brand,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.brand,
        elevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.gray,
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      textTheme: _productivityTextTheme,
      dividerColor: AppColors.divider,
    );
  }

  /// Sans-serif text theme for productivity screens (tasks, dashboard).
  static TextTheme get _productivityTextTheme {
    return const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: AppColors.brand,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.brand,
      ),
      titleLarge: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.brand,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.brand,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: AppColors.brand,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: AppColors.brand,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        color: AppColors.gray,
      ),
      labelLarge: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.accent,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    );
  }

  /// Serif text styles for faith/prayer screens.
  static TextStyle get faithHeading => GoogleFonts.playfairDisplay(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.brand,
      );

  static TextStyle get faithSubheading => GoogleFonts.lora(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.brand,
      );

  static TextStyle get faithBody => GoogleFonts.lora(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF2C2C2E),
        height: 1.7,
      );

  static TextStyle get faithPrayer => GoogleFonts.lora(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.italic,
        color: AppColors.brand,
        height: 1.8,
      );

  static TextStyle get faithLabel => GoogleFonts.lora(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.faithGold,
        letterSpacing: 1.5,
      );

  static TextStyle get faithPatronage => GoogleFonts.lora(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.italic,
        color: AppColors.faithGold,
      );
}
