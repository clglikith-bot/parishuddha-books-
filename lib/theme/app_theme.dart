import 'package:flutter/material.dart';

class AppColors {
  static const forestGreen = Color(0xFF1B4332);
  static const deepForest = Color(0xFF122D21);
  static const sageForest = Color(0xFF2D6A4F);
  static const cream = Color(0xFFFAF6EE);
  static const warmCard = Color(0xFFF3ECE0);
  static const gold = Color(0xFFC8A24A);
  static const softGold = Color(0xFFE5CE8D);
  static const inkDark = Color(0xFF1A2420);
  static const inkMuted = Color(0xFF56635C);

  // Dark mode
  static const darkBg = Color(0xFF0E1A15);
  static const darkSurface = Color(0xFF162720);
  static const darkCard = Color(0xFF1C3229);
  static const darkInk = Color(0xFFF2EDE2);
  static const darkMuted = Color(0xFFAAB8B0);
}

class AppTheme {
  static const List<String> teluguFallback = [
    'Noto Sans Telugu',
    'Lohit Telugu',
    'Roboto',
  ];

  static ThemeData lightTheme() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: const ColorScheme.light(
        primary: AppColors.forestGreen,
        onPrimary: Colors.white,
        secondary: AppColors.gold,
        onSecondary: AppColors.deepForest,
        surface: AppColors.cream,
        onSurface: AppColors.inkDark,
        surfaceContainerHighest: AppColors.warmCard,
      ),
      scaffoldBackgroundColor: AppColors.cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.forestGreen,
        foregroundColor: AppColors.cream,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.25)),
        ),
      ),
      dividerColor: AppColors.gold.withValues(alpha: 0.22),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.inkDark,
        displayColor: AppColors.deepForest,
        fontFamilyFallback: teluguFallback,
      ),
    );
  }

  static ThemeData darkTheme() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        onPrimary: AppColors.deepForest,
        secondary: AppColors.softGold,
        onSecondary: AppColors.deepForest,
        surface: AppColors.darkBg,
        onSurface: AppColors.darkInk,
        surfaceContainerHighest: AppColors.darkCard,
      ),
      scaffoldBackgroundColor: AppColors.darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.darkInk,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.2)),
        ),
      ),
      dividerColor: AppColors.gold.withValues(alpha: 0.18),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.darkInk,
        displayColor: AppColors.darkInk,
        fontFamilyFallback: teluguFallback,
      ),
    );
  }
}
