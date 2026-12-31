import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/emoji_tile.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../bills/providers/bill_provider.dart';
import '../../settings/services/backup_service.dart';
import '../../settings/widgets/restore_dialog.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../models/online_backup.dart';
import '../services/api_client.dart';
import '../services/auto_backup.dart';
import '../services/session_store.dart';
import '../widgets/auth_form.dart';
import '../widgets/backup_name_dialog.dart';

/// Login dan cadangan di server.
class OnlineScreen extends StatefulWidget {
  const OnlineScreen({super.key, this.onRestored});

  /// Diisi saat dibuka dari pengaturan awal: cadangan terbaru langsung
  /// ditawarkan, lalu ini dipanggil setelah dipulihkan.
  final VoidCallback? onRestored;

  @override
  State<OnlineScreen> createState() => _OnlineScreenState();
}

class _OnlineScreenState extends State<OnlineScreen> {
  /// Null selama dibaca dari HP.
  Session? _session;

  /// Null selama daftar belum berhasil dimuat.
  List<OnlineBackup>? _backups;
  String? _error;
  bool _busy = false;
  bool _auto = true;
  DateTime? _autoAt;

  ApiClient get _api => ApiClient(
        _session!.serverUrl,
        token: _session!.account?.token,
      );

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final session = await SessionStore.load();
    if (!mounted) return;
    setState(() => _session = session);
    if (session.account != null) await _run(_load);
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Menjalankan satu aksi. Aksi lain diabaikan selama belum selesai.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on ApiException catch (e) {
      // Token habis masa berlakunya: minta login lagi.
      if (e.statusCode == 401 && _session?.account != null) await _forget();
      _show(e.message);
    } on FormatException {
      _show('Cadangan di server rusak atau bukan dari DompetKos.');
    } catch (_) {
      _show('Terjadi kesalahan, coba lagi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Gagal memuat ditampilkan di halaman, bukan hanya sebentar di bawah.
  Future<void> _load() async {
    if (mounted) setState(() => _error = null);
    final auto = await SessionStore.isAutoBackupOn();
    final autoAt = await SessionStore.autoBackupTime();
    if (mounted) {
      setState(() {
        _auto = auto;
        _autoAt = autoAt;
      });
    }
    try {
      final backups = await _api.listBackups();
      if (mounted) setState(() => _backups = backups);
    } on ApiException catch (e) {
      if (e.statusCode == 401) rethrow;
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _forget() async {
    await SessionStore.logout();
    final session = await SessionStore.load();
    if (!mounted) return;
    setState(() {
      // Alamat yang sedang dipakai dipertahankan.
      _session = Session(serverUrl: _session?.serverUrl ?? session.serverUrl);
      _backups = null;
      _error = null;
    });
  }

  Future<void> _signIn(AuthInput input) async {
    await _run(() async {
      setState(() => _session = Session(serverUrl: input.serverUrl));
      final name = input.name;
      final account = name == null
          ? await _api.login(email: input.email, password: input.password)
          : await _api.register(
              name: name,
              email: input.email,
              password: input.password,
            );
      await SessionStore.save(input.serverUrl, account);
      if (!mounted) return;
      setState(
        () =>
            _session = Session(serverUrl: input.serverUrl, account: account),
      );
      // Tidak melakukan apa-apa kalau HP ini belum punya data.
      await AutoBackup.instance.run();
      await _load();
    });

    final backups = _backups;
    if (!mounted || widget.onRestored == null) return;
    if (backups != null && backups.isNotEmpty) await _restore(backups.first);
  }

  Future<void> _setAuto(bool value) async {
    await SessionStore.setAutoBackup(value);
    if (!mounted) return;
    setState(() => _auto = value);
    if (value) await _run(_backupNow);
  }

  Future<void> _backupNow() async {
    await AutoBackup.instance.run();
    await _load();
  }

  String get _autoStatus {
    final at = _autoAt;
    if (at == null) return 'Terkirim sendiri setiap data berubah';
    String two(int n) => '$n'.padLeft(2, '0');
    return 'Terakhir ${DateFormatter.pendek(at)}, '
        '${two(at.hour)}.${two(at.minute)}';
  }

  Future<String?> _askName(String title, String initial) => showDialog<String>(
        context: context,
        builder: (_) => BackupNameDialog(title: title, initial: initial),
      );

  Future<void> _upload() async {
    final name = await _askName(
      'Unggah cadangan',
      'Cadangan ${DateFormatter.pendek(DateTime.now())}',
    );
    if (name == null) return;

    await _run(() async {
      final data = await BackupService(DatabaseHelper.instance).export();
      await _api.upload(name: name, data: data);
      _show('Cadangan terunggah.');
      await _load();
    });
  }

  Future<void> _restore(OnlineBackup backup) async {
    final transactions = context.read<TransactionProvider>();
    final bills = context.read<BillProvider>();

    await _run(() async {
      final service = BackupService(DatabaseHelper.instance);
      final data = service.parse(await _api.download(backup.id));
      if (!mounted || !await confirmRestore(context, data)) return;

      await service.restore(data);
      // Data lama di server jangan tertimpa hasil pemulihan.
      await SessionStore.forgetAutoBackup();
      await transactions.load();
      await bills.load();
      _show('Data berhasil dipulihkan.');
      widget.onRestored?.call();
    });
  }

  Future<void> _rename(OnlineBackup backup) async {
    final name = await _askName('Ganti nama', backup.name);
    if (name == null) return;

    await _run(() async {
      await _api.rename(backup.id, name);
      await _load();
    });
  }

  Future<void> _delete(OnlineBackup backup) async {
    final confirmed = await showConfirm(
      context,
      emoji: '🗑️',
      title: 'Hapus cadangan?',
      message: '"${backup.name}" akan dihapus dari server.',
      action: 'Hapus',
      danger: true,
    );
    if (!confirmed) return;

    await _run(() async {
      await _api.delete(backup.id);
      await _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    final account = session?.account;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cadangan online'),
        actions: [
          if (account != null) ...[
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: _busy ? null : () => _run(_load),
              icon: const Icon(Icons.refresh),
            ),
            IconButton(
              tooltip: 'Keluar',
              onPressed: _busy ? null : () => _run(_forget),
              icon: const Icon(Icons.logout),
            ),
          ],
        ],
      ),
      body: switch (session) {
        null => const Center(child: CircularProgressIndicator()),
        Session(account: null, :final serverUrl) => AuthForm(
            serverUrl: serverUrl,
            isLoading: _busy,
            onSubmit: _signIn,
          ),
        _ => _list(account!),
      },
    );
  }

  Widget _list(Account account) {
    final backups = _backups;

    return Column(
      children: [
        if (_busy) const LinearProgressIndicator(),
        Card(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            children: [
              ListTile(
                leading: const EmojiTile('☁️'),
                title: Text(account.name),
                subtitle: Text(account.email),
              ),
              if (widget.onRestored == null)
                SwitchListTile(
                  title: const Text('Cadangan otomatis'),
                  subtitle: Text(_autoStatus),
                  value: _auto,
                  onChanged: _busy ? null : _setAuto,
                ),
            ],
          ),
        ),
        // HP yang belum punya data tidak perlu mengunggah.
        if (widget.onRestored == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CustomButton(
              label: 'Unggah cadangan',
              icon: Icons.cloud_upload_outlined,
              onPressed: _busy ? null : _upload,
            ),
          ),
        Expanded(
          child: switch ((_error, backups)) {
            (final String error, _) => SingleChildScrollView(
                child: EmptyState(
                  icon: Icons.cloud_off,
                  emoji: '📡',
                  title: 'Gagal memuat',
                  message: error,
                  action: TextButton(
                    onPressed: _busy ? null : () => _run(_load),
                    child: const Text('Coba lagi'),
                  ),
                ),
              ),
            (_, null) => const SizedBox.shrink(),
            (_, []) => const SingleChildScrollView(
                child: EmptyState(
                  icon: Icons.cloud_outlined,
                  emoji: '☁️',
                  title: 'Belum ada cadangan',
                  message: 'Unggah cadangan pertamamu.',
                ),
              ),
            (_, final List<OnlineBackup> items) => ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) => _tile(items[index]),
              ),
          },
        ),
      ],
    );
  }

  Widget _tile(OnlineBackup backup) => Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        clipBehavior: Clip.antiAlias,
        child: _backupRow(backup),
      );

  Widget _backupRow(OnlineBackup backup) => ListTile(
        leading: const EmojiTile('📄'),
        title: Text(backup.name),
        subtitle: Text(
          '${DateFormatter.pendek(backup.createdAt)}, '
          '${(backup.size / 1024).ceil()} KB',
        ),
        onTap: _busy ? null : () => _restore(backup),
        trailing: PopupMenuButton<Future<void> Function(OnlineBackup)>(
          enabled: !_busy,
          onSelected: (action) => action(backup),
          itemBuilder: (_) => [
            PopupMenuItem(value: _restore, child: const Text('Pulihkan')),
            PopupMenuItem(value: _rename, child: const Text('Ganti nama')),
            PopupMenuItem(value: _delete, child: const Text('Hapus')),
          ],
        ),
      );
}
