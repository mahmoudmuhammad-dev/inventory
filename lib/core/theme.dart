import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF5C3D1E);
  static const Color primaryLight = Color(0xFF8B5E3C);
  static const Color primaryDark = Color(0xFF3D2710);
  static const Color accent = Color(0xFFD4860B);
  static const Color accentLight = Color(0xFFF5A623);
  static const Color background = Color(0xFFFFF8EE);
  static const Color backgroundDark = Color(0xFF1A1008);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF2C1A0E);
  static const Color cardDark = Color(0xFF3D2510);
  static const Color success = Color(0xFF2E7D32);
  static const Color error = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFE65100);
  static const Color textPrimary = Color(0xFF1C1007);
  static const Color textSecondary = Color(0xFF6B4C2A);
  static const Color textHint = Color(0xFFB08060);
  static const Color textPrimaryDark = Color(0xFFF5ECD8);
  static const Color textSecondaryDark = Color(0xFFD4A870);
  static const Color divider = Color(0xFFE8D5B7);
  static const Color dividerDark = Color(0xFF4A2E15);
}

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.surface,
      error: AppColors.error,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: AppColors.textPrimary,
    ),
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: 'Cairo',
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.divider, width: 1),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontFamily: 'Cairo'),
      hintStyle: const TextStyle(color: AppColors.textHint, fontFamily: 'Cairo'),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.primary,
      selectedItemColor: AppColors.accentLight,
      unselectedItemColor: Colors.white60,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.background,
      selectedColor: AppColors.primary,
      labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.divider, thickness: 1),
    textTheme: _textTheme(AppColors.textPrimary),
    iconTheme: const IconThemeData(color: AppColors.primary),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: AppColors.accentLight,
      secondary: AppColors.accent,
      surface: AppColors.surfaceDark,
      error: const Color(0xFFEF9A9A),
      onPrimary: AppColors.primaryDark,
      onSecondary: AppColors.primaryDark,
      onSurface: AppColors.textPrimaryDark,
    ),
    scaffoldBackgroundColor: AppColors.backgroundDark,
    fontFamily: 'Cairo',
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primaryDark,
      foregroundColor: AppColors.textPrimaryDark,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryDark,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.cardDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.dividerDark, width: 1),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accentLight,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.accentLight,
        side: const BorderSide(color: AppColors.accentLight),
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.dividerDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.dividerDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accentLight, width: 1.5),
      ),
      labelStyle: const TextStyle(color: AppColors.textSecondaryDark, fontFamily: 'Cairo'),
      hintStyle: TextStyle(color: AppColors.textSecondaryDark.withOpacity(0.5), fontFamily: 'Cairo'),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.primaryDark,
      selectedItemColor: AppColors.accentLight,
      unselectedItemColor: Colors.white38,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.dividerDark, thickness: 1),
    textTheme: _textTheme(AppColors.textPrimaryDark),
    iconTheme: const IconThemeData(color: AppColors.accentLight),
  );

  static TextTheme _textTheme(Color color) => TextTheme(
    displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: color, fontFamily: 'Cairo'),
    displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: color, fontFamily: 'Cairo'),
    headlineLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: color, fontFamily: 'Cairo'),
    headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: color, fontFamily: 'Cairo'),
    headlineSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: color, fontFamily: 'Cairo'),
    titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color, fontFamily: 'Cairo'),
    titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: color, fontFamily: 'Cairo'),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color, fontFamily: 'Cairo'),
    bodyLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: color, fontFamily: 'Cairo'),
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: color, fontFamily: 'Cairo'),
    bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: color, fontFamily: 'Cairo'),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color, fontFamily: 'Cairo'),
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color, fontFamily: 'Cairo'),
    labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: color, fontFamily: 'Cairo'),
  );
}
