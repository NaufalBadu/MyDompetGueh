import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../models/online_backup.dart';

/// Kegagalan yang pesannya aman ditampilkan ke pengguna.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;

  /// Null kalau server tidak terjangkau atau balasannya tidak dikenali.
  final int? statusCode;

  @override
  String toString() => message;
}

/// Akun yang sedang login.
class Account {
  const Account({required this.token, required this.name, required this.email});

  factory Account.fromMap(Map<String, Object?> map) {
    final user = map['user'] as Map<String, Object?>;
    return Account(
      token: map['token'] as String,
      name: user['name'] as String,
      email: user['email'] as String,
    );
  }

  final String token;
  final String name;
  final String email;
}

/// Pemanggil REST API DompetKos.
class ApiClient {
  ApiClient(
    this.baseUrl, {
    this.token,
    this.timeout = const Duration(seconds: 30),
  });

  static const offlineMessage =
      'Tidak bisa menghubungi server. Cek internet dan alamat server. '
      'Pencatatan tetap bisa dipakai tanpa internet.';

  final String baseUrl;
  final String? token;
  final Duration timeout;

  /// Null kalau bukan alamat http atau https.
  static Uri? parseBase(String text) {
    final uri = Uri.tryParse(text.trim().replaceFirst(RegExp(r'/+$'), ''));
    final valid = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    return valid ? uri : null;
  }

  Future<Account> register({
    required String name,
    required String email,
    required String password,
  }) =>
      _send(
        'POST',
        '/auth/register',
        body: {'name': name, 'email': email, 'password': password},
        read: (data) => Account.fromMap(data as Map<String, Object?>),
      );

  Future<Account> login({required String email, required String password}) =>
      _send(
        'POST',
        '/auth/login',
        body: {'email': email, 'password': password},
        read: (data) => Account.fromMap(data as Map<String, Object?>),
      );

  Future<List<OnlineBackup>> listBackups() => _send(
        'GET',
        '/backups',
        read: (data) => [
          for (final item in data as List<Object?>)
            OnlineBackup.fromMap(item as Map<String, Object?>),
        ],
      );

  /// Mengembalikan id cadangan yang baru.
  Future<int> upload({required String name, required String data}) => _send(
        'POST',
        '/backups',
        body: {'name': name, 'data': data},
        read: (data) => (data as Map<String, Object?>)['id'] as int,
      );

  /// Teks JSON cadangan, sama dengan file ekspor.
  Future<String> download(int id) => _send(
        'GET',
        '/backups/$id',
        read: (data) => (data as Map<String, Object?>)['data'] as String,
      );

  Future<void> rename(int id, String name) =>
      _send('PUT', '/backups/$id', body: {'name': name}, read: (_) {});

  Future<void> delete(int id) => _send('DELETE', '/backups/$id', read: (_) {});

  Future<T> _send<T>(
    String method,
    String path, {
    Map<String, Object?>? body,
    required T Function(Object? data) read,
  }) async {
    final base = parseBase(baseUrl);
    if (base == null) throw const ApiException('Alamat server tidak valid');

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      Future<(int, String)> exchange() async {
        final request =
            await client.openUrl(method, Uri.parse('$base/api$path'));
        if (token != null) {
          request.headers
              .set(HttpHeaders.authorizationHeader, 'Bearer $token');
        }
        if (body != null) {
          final bytes = utf8.encode(jsonEncode(body));
          request.headers.contentType = ContentType.json;
          request.contentLength = bytes.length;
          request.add(bytes);
        }
        final response = await request.close();
        return (response.statusCode, await utf8.decodeStream(response));
      }

      final (status, text) = await exchange().timeout(timeout);
      final Object? data = text.isEmpty ? null : jsonDecode(text);
      if (status < 200 || status >= 300) {
        final message = data is Map ? data['message'] : null;
        throw ApiException(
          message is String ? message : 'Server menolak permintaan ($status)',
          statusCode: status,
        );
      }
      return read(data);
    } on ApiException {
      rethrow;
    } on IOException {
      throw const ApiException(offlineMessage);
    } on TimeoutException {
      throw const ApiException(offlineMessage);
    } on FormatException {
      throw const ApiException('Balasan server tidak dikenali');
    } on TypeError {
      throw const ApiException('Balasan server tidak dikenali');
    } finally {
      client.close(force: true);
    }
  }
}
