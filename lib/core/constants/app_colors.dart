import 'package:flutter/material.dart';

/// Satu set warna aplikasi.
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.primary,
    required this.warning,
    required this.danger,
    required this.textPrimary,
    required this.textSecondary,
  });

  /// Putih. Warna teks dibuat lebih tua supaya tetap terbaca.
  static const light = AppPalette(
    brightness: Brightness.light,
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF1F5F3),
    primary: Color(0xFF127A4B),
    warning: Color(0xFF8A5A00),
    danger: Color(0xFFC0353B),
    textPrimary: Color(0xFF14201A),
    textSecondary: Color(0xFF56675D),
  );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    background: Color(0xFF101512),
    surface: Color(0xFF1B2520),
    primary: Color(0xFF62D99B),
    warning: Color(0xFFE5B95C),
    danger: Color(0xFFE56B6F),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA6B5AA),
  );

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color primary;
  final Color warning;
  final Color danger;
  final Color textPrimary;
  final Color textSecondary;
}

/// Warna mode yang sedang dipakai. Semua warna aplikasi diambil dari sini.
/// Nilainya bisa berganti, jadi tidak bisa dipakai di dalam `const`.
abstract final class AppColors {
  static AppPalette current = AppPalette.light;

  static Color get background => current.background;
  static Color get surface => current.surface;
  static Color get primary => current.primary;
  static Color get warning => current.warning;
  static Color get danger => current.danger;
  static Color get textPrimary => current.textPrimary;
  static Color get textSecondary => current.textSecondary;
}
