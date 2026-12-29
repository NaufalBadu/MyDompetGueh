import 'package:flutter/services.dart';

/// Jembatan ke pemilih file Android (lihat MainActivity.kt).
class FileService {
  const FileService();

  static const _channel = MethodChannel('dompetkos/files');

  /// False kalau pengguna membatalkan.
  Future<bool> save({
    required String name,
    required String mime,
    required String content,
  }) async {
    final saved = await _channel.invokeMethod<bool>('save', {
      'name': name,
      'mime': mime,
      'content': content,
    });
    return saved ?? false;
  }

  /// Isi file sebagai teks. Null kalau pengguna membatalkan.
  Future<String?> open() => _channel.invokeMethod<String>('open');
}
