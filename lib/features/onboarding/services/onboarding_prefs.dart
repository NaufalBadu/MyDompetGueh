import 'package:shared_preferences/shared_preferences.dart';

/// Mengingat apakah onboarding sudah pernah diselesaikan.
abstract final class OnboardingPrefs {
  static const _key = 'onboarding_done';

  static Future<bool> isDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  static Future<void> setDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }
}
