import 'dart:async';
import 'dart:convert';

import '../../../core/database/database_helper.dart';
import '../../periods/repositories/period_repository.dart';
import '../../settings/services/backup_service.dart';
import 'api_client.dart';
import 'session_store.dart';

/// Mengirim cadangan ke server tanpa diminta, selama sudah login.
///
/// Yang dihapus hanya cadangan otomatis buatan HP ini sebelumnya, jadi HP
/// baru atau data yang baru dipulihkan tidak menimpa salinan lama.
class AutoBackup {
  AutoBackup(this._helper, {this._client});

  static final instance = AutoBackup(DatabaseHelper.instance);

  static const backupName = 'Cadangan otomatis';

  final DatabaseHelper _helper;

  /// Hanya diisi saat testing.
  final ApiClient Function(Session session)? _client;

  Timer? _timer;
  Future<void> _last = Future.value();

  /// Menunggu sebentar supaya perubahan beruntun cukup dikirim sekali.
  void schedule() {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 5), run);
  }

  /// Berurutan. Gagal (misalnya tanpa internet) dicoba lagi lain kali.
  Future<void> run() => _last = _last.then((_) => _run()).catchError((_) {});

  Future<void> _run() async {
    final session = await SessionStore.load();
    final account = session.account;
    if (account == null || !await SessionStore.isAutoBackupOn()) return;
    // Belum ada periode berarti belum ada yang perlu dicadangkan.
    if (await PeriodRepository(_helper).getActive() == null) return;

    final data = await BackupService(_helper).export();
    // Waktu ekspor tidak ikut dibandingkan.
    final tables = (jsonDecode(data) as Map<String, Object?>)['tables'];
    final fingerprint = '${jsonEncode(tables).hashCode}';
    if (fingerprint == await SessionStore.autoBackupFingerprint()) return;

    final api = _client?.call(session) ??
        ApiClient(session.serverUrl, token: account.token);
    final oldId = await SessionStore.autoBackupId();
    final id = await api.upload(name: backupName, data: data);
    await SessionStore.saveAutoBackup(id, fingerprint, DateTime.now());
    // Dihapus setelah yang baru tersimpan, jadi selalu ada satu salinan.
    if (oldId != null) await api.delete(oldId);
  }
}
