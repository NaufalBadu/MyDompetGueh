import 'package:shared_preferences/shared_preferences.dart';

/// Pilihan pengingat. Keduanya mati sampai dinyalakan pengguna.
abstract final class NotificationPrefs {
  static const billKey = 'notify_bills';
  static const dailyKey = 'notify_daily';

  static Future<bool> get(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? false;
  }

  static Future<void> set(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }
}
