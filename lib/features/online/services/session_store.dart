import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

/// Alamat server dan akun yang tersimpan di HP. Kata sandi tidak disimpan.
class Session {
  const Session({required this.serverUrl, this.account});

  final String serverUrl;

  /// Null kalau belum login.
  final Account? account;
}

abstract final class SessionStore {
  /// Bisa diganti saat build: --dart-define=API_URL=https://...
  /// Bawaannya alamat laptop dilihat dari emulator Android.
  static const defaultUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  static const _url = 'online_url';
  static const _token = 'online_token';
  static const _name = 'online_name';
  static const _email = 'online_email';
  static const _autoOn = 'online_auto';
  static const _autoId = 'online_auto_id';
  static const _autoPrint = 'online_auto_fingerprint';
  static const _autoAt = 'online_auto_at';

  static Future<Session> load() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_token);
    return Session(
      serverUrl: prefs.getString(_url) ?? defaultUrl,
      account: token == null
          ? null
          : Account(
              token: token,
              name: prefs.getString(_name) ?? '',
              email: prefs.getString(_email) ?? '',
            ),
    );
  }

  static Future<void> save(String serverUrl, Account account) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_url, serverUrl);
    await prefs.setString(_token, account.token);
    await prefs.setString(_name, account.name);
    await prefs.setString(_email, account.email);
  }

  /// Alamat server tetap disimpan.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_token);
    await prefs.remove(_name);
    await prefs.remove(_email);
    await forgetAutoBackup();
  }

  /// Menyala kecuali dimatikan pengguna.
  static Future<bool> isAutoBackupOn() async =>
      (await SharedPreferences.getInstance()).getBool(_autoOn) ?? true;

  static Future<void> setAutoBackup(bool value) async =>
      (await SharedPreferences.getInstance()).setBool(_autoOn, value);

  static Future<int?> autoBackupId() async =>
      (await SharedPreferences.getInstance()).getInt(_autoId);

  static Future<String?> autoBackupFingerprint() async =>
      (await SharedPreferences.getInstance()).getString(_autoPrint);

  static Future<DateTime?> autoBackupTime() async {
    final prefs = await SharedPreferences.getInstance();
    return DateTime.tryParse(prefs.getString(_autoAt) ?? '');
  }

  static Future<void> saveAutoBackup(
    int id,
    String fingerprint,
    DateTime at,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_autoId, id);
    await prefs.setString(_autoPrint, fingerprint);
    await prefs.setString(_autoAt, at.toIso8601String());
  }

  /// Cadangan otomatis berikutnya dibuat baru, yang lama tetap di server.
  static Future<void> forgetAutoBackup() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_autoId);
    await prefs.remove(_autoPrint);
    await prefs.remove(_autoAt);
  }
}
