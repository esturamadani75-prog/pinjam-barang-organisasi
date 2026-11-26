import 'package:flutter/material.dart';

/// Warna dan gaya dasar aplikasi, mengikuti docs/design/README.md.
class AppTheme {
  AppTheme._();

  static const Color primary = Color(0xFF2F6BC6);
  static const Color navy = Color(0xFF14284B);
  static const Color background = Color(0xFFF7F9FC);
  static const Color danger = Color(0xFFD14343);

  static const double radius = 12;

  static ThemeData get light {
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: primary),
      scaffoldBackgroundColor: background,
      // Tinggi tombol 48. Lebarnya mengikuti tempatnya: penuh di dalam
      // ListView atau Column stretch, secukupnya di dalam dialog.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: rounded,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: rounded,
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
      ),
    );
  }
}
