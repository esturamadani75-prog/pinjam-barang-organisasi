import 'package:flutter/material.dart';

/// Warna dan gaya dasar aplikasi, mengikuti docs/design/README.md.
///
/// Sebagian besar tampilan (kartu, kolom isian, app bar, chip, navigasi)
/// diatur dari sini supaya semua halaman otomatis seragam.
class AppTheme {
  AppTheme._();

  static const Color primary = Color(0xFF2F6BC6);
  static const Color primaryDark = Color(0xFF1D4E9E);
  static const Color navy = Color(0xFF14284B);
  static const Color accent = Color(0xFF16A394);
  static const Color background = Color(0xFFF4F7FB);
  static const Color line = Color(0xFFE1E8F2);
  static const Color danger = Color(0xFFD14343);
  static const Color warning = Color(0xFFE08A00);
  static const Color success = Color(0xFF1E8E5A);

  static const double radius = 16;

  /// Latar header bergradasi di beranda, login, profil, dan dashboard.
  static const LinearGradient headerGradient = LinearGradient(
    colors: [primaryDark, primary, Color(0xFF4F8EE8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: accent,
    );
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarThemeData(
        backgroundColor: background,
        foregroundColor: navy,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: navy,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: const BorderSide(color: line),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: _border(line),
        enabledBorder: _border(line),
        focusedBorder: _border(primary, 1.6),
        errorBorder: _border(danger),
        focusedErrorBorder: _border(danger, 1.6),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: primary.withValues(alpha: 0.14),
        side: const BorderSide(color: line),
        shape: const StadiumBorder(),
        labelStyle: const TextStyle(fontWeight: FontWeight.w500),
      ),
      // Tinggi tombol 50. Lebarnya mengikuti tempatnya: penuh di dalam
      // ListView atau Column stretch, secukupnya di dalam dialog.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 50),
          shape: rounded,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 50),
          shape: rounded,
          side: const BorderSide(color: line),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: primary.withValues(alpha: 0.14),
        elevation: 3,
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme: const DividerThemeData(color: line, space: 1),
    );
  }
}
