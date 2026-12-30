import 'package:flutter/material.dart';

/// Satu set warna aplikasi.
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.primary,
    required this.success,
    required this.warning,
    required this.danger,
    required this.textPrimary,
    required this.textSecondary,
    required this.soft,
    required this.softPeach,
    required this.softPink,
    required this.softMint,
  });

  /// Terang: putih keunguan dengan ungu sebagai warna utama.
  static const light = AppPalette(
    brightness: Brightness.light,
    background: Color(0xFFFAF9FF),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFF5B3BE0),
    success: Color(0xFF0A7563),
    warning: Color(0xFF8A5A00),
    danger: Color(0xFFC0353B),
    textPrimary: Color(0xFF231C4B),
    textSecondary: Color(0xFF625C85),
    soft: Color(0xFFEEEBFF),
    softPeach: Color(0xFFFFEDC9),
    softPink: Color(0xFFFFDCE8),
    softMint: Color(0xFFD3F3EC),
  );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    background: Color(0xFF13111F),
    surface: Color(0xFF201D31),
    primary: Color(0xFFA996FF),
    success: Color(0xFF5FD6BC),
    warning: Color(0xFFE5B95C),
    danger: Color(0xFFFF8A90),
    textPrimary: Color(0xFFF3F1FF),
    textSecondary: Color(0xFFB5AFD6),
    soft: Color(0xFF302A4D),
    softPeach: Color(0xFF3D3222),
    softPink: Color(0xFF3F2433),
    softMint: Color(0xFF183A34),
  );

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color primary;

  /// Pemasukan, lunas, dan hal baik lainnya.
  final Color success;
  final Color warning;
  final Color danger;
  final Color textPrimary;
  final Color textSecondary;

  /// Latar lembut untuk ikon dan kartu kecil.
  final Color soft;
  final Color softPeach;
  final Color softPink;
  final Color softMint;
}

/// Warna mode yang sedang dipakai. Semua warna aplikasi diambil dari sini.
/// Nilainya bisa berganti, jadi tidak bisa dipakai di dalam `const`.
abstract final class AppColors {
  static AppPalette current = AppPalette.light;

  static Color get background => current.background;
  static Color get surface => current.surface;
  static Color get primary => current.primary;
  static Color get success => current.success;
  static Color get soft => current.soft;
  static Color get softPeach => current.softPeach;
  static Color get softPink => current.softPink;
  static Color get softMint => current.softMint;

  /// Gradasi kartu utama. Sama di kedua mode, teksnya selalu putih.
  static const heroGradient = [Color(0xFF6444E8), Color(0xFF9A3FD0)];
  static Color get warning => current.warning;
  static Color get danger => current.danger;
  static Color get textPrimary => current.textPrimary;
  static Color get textSecondary => current.textSecondary;
}
