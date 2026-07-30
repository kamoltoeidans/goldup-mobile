/// App theme configuration for Gold Tracker.
///
/// Defines colors, typography, and component styles.
/// Using a gold/amber accent to match the gold theme.
library;

import 'package:flutter/material.dart';

/// Application theme data
class AppTheme {
  AppTheme._();

  /// Primary color - gold/amber to match the app's focus on gold
  static const Color primaryGold = Color(0xFFD4AF37);

  /// Dark gold for accents
  static const Color darkGold = Color(0xFFB8860B);

  /// Light theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryGold,
        brightness: Brightness.light,
        primary: primaryGold,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  /// Dark theme (optional - for future dark mode support)
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryGold,
        brightness: Brightness.dark,
        primary: primaryGold,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
