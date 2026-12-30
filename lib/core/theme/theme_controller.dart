import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_colors.dart';

/// Pilihan mode terang atau gelap. Bawaannya terang.
abstract final class ThemeController {
  static const _key = 'dark_mode';

  static final isDark = ValueNotifier<bool>(false);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _apply(prefs.getBool(_key) ?? false);
  }

  static Future<void> setDark(bool value) async {
    _apply(value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }

  static void _apply(bool value) {
    AppColors.current = value ? AppPalette.dark : AppPalette.light;
    isDark.value = value;
  }
}
