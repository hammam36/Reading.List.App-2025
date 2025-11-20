import 'package:flutter/material.dart';

/// ===============================================================
///                      WARNA OSIS SMA
/// ===============================================================
/// Biru OSIS: biru keabu-abuan tenang
/// Abu OSIS: abu muda lembut
/// Putih: tetap clean
///
/// Mode gelap: biru gelap + abu gelap smooth
/// ===============================================================

class AppColors {
  // === LIGHT MODE (OSIS) ===
  static const primary        = Color(0xFF3A5A7A); // Biru OSIS utama
  static const primaryLight   = Color(0xFF6F8CA8); // Biru muda, highlight
  static const secondary      = Color(0xFFDDE1E7); // Abu OSIS (card/section)
  static const accent         = Color(0xFF2C3E50); // Biru tua aksen
  static const background     = Color(0xFFFFFFFF); // Putih bersih
  static const surface        = Color(0xFFF4F6F9); // Abu sangat terang
  static const error          = Color(0xFFE53935); // Merah standard
  static const text           = Color(0xFF1F2A36); // Hitam kebiruan
  static const textSecondary  = Color(0xFF6D6D6D); // Abu teks
}

class AppTheme {
  /// =======================
  ///        DARK THEME
  /// =======================
  static final darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF121A24), // Biru gelap
    primaryColor: AppColors.primary,
    colorScheme: ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.primaryLight,
      surface: const Color(0xFF1E2833),
      error: AppColors.error,
      onPrimary: Colors.white,         // text di atas biru: putih
      onSecondary: Colors.white,
      onSurface: Colors.white70,
      onError: Colors.white,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF121A24),
      elevation: 1,
      foregroundColor: Colors.white,
    ),

    cardTheme: CardThemeData(
      color: const Color(0xFF1E2833),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),

    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70),
      titleLarge: TextStyle(
        color: AppColors.primaryLight,
        fontWeight: FontWeight.bold,
      ),
      labelSmall: TextStyle(
        color: AppColors.primaryLight,
        fontWeight: FontWeight.w600,
      ),
    ),

    iconTheme: const IconThemeData(color: AppColors.primaryLight),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1E2833),
      focusColor: AppColors.primaryLight,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primaryLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primaryLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      labelStyle: const TextStyle(color: AppColors.primaryLight),
      hintStyle: const TextStyle(color: Colors.white60),
    ),
  );

  /// =======================
  ///        LIGHT THEME
  /// =======================
  static final lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.background,
    primaryColor: AppColors.primary,
    colorScheme: ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
      error: AppColors.error,
      onPrimary: Colors.white,         // text on blue
      onSecondary: AppColors.text,
      onSurface: AppColors.text,
      onError: Colors.white,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 1,
      foregroundColor: AppColors.text,
    ),

    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),

    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: AppColors.text),
      bodyMedium: TextStyle(color: AppColors.textSecondary),
      titleLarge: TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.bold,
      ),
      labelSmall: TextStyle(
        color: AppColors.primaryLight,
        fontWeight: FontWeight.w600,
      ),
    ),

    iconTheme: const IconThemeData(color: AppColors.primary),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      focusColor: AppColors.primaryLight,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.secondary),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.secondary),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      labelStyle: const TextStyle(color: AppColors.primary),
      hintStyle: const TextStyle(color: AppColors.textSecondary),
    ),
  );
}
