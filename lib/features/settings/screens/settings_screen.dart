import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/database/database_helper.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_card.dart';
import '../../bills/providers/bill_provider.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../services/backup_service.dart';
import '../services/file_service.dart';
import '../widgets/name_dialog.dart';
import 'category_screen.dart';

/// Profil dan pengelolaan data.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final provider = context.read<TransactionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => NameDialog(initial: provider.userName ?? ''),
    );
    if (name == null) return;

    try {
      await provider.saveName(name);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan, coba lagi.')),
      );
    }
  }

  Future<void> _backup(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    void show(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));

    try {
      final content = await BackupService(DatabaseHelper.instance).export();
      final today = DateFormatter.keDatabase(DateTime.now());
      final saved = await const FileService().save(
        name: 'dompetkos-$today.json',
        mime: 'application/json',
        content: content,
      );
      if (saved) show('Cadangan tersimpan.');
    } on MissingPluginException {
      show('Fitur ini hanya tersedia di Android.');
    } catch (_) {
      show('Gagal membuat cadangan.');
    }
  }

  Future<void> _restore(BuildContext context) async {
    final transactions = context.read<TransactionProvider>();
    final bills = context.read<BillProvider>();
    final messenger = ScaffoldMessenger.of(context);
    void show(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));
    final service = BackupService(DatabaseHelper.instance);

    try {
      final text = await const FileService().open();
      if (text == null) return;
      final data = service.parse(text);
      if (!context.mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Pulihkan data?'),
          content: Text(
            'Cadangan ${DateFormatter.panjang(data.exportedAt)} berisi '
            '${data.transactionCount} transaksi. Semua data sekarang akan '
            'diganti.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(true),
              child: const Text('Pulihkan'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;

      await service.restore(data);
      await transactions.load();
      await bills.load();
      show('Data berhasil dipulihkan.');
    } on MissingPluginException {
      show('Fitur ini hanya tersedia di Android.');
    } on FormatException {
      show('File ini bukan cadangan DompetKos yang utuh.');
    } catch (_) {
      show('Gagal memulihkan data.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<TransactionProvider>().userName;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CustomCard(
            padding: EdgeInsets.zero,
            onTap: () => _editName(context),
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(name ?? 'Belum ada nama'),
              subtitle: const Text('Profil, ketuk untuk mengubah nama'),
              trailing: const Icon(Icons.edit_outlined),
            ),
          ),
          const SizedBox(height: 12),
          CustomCard(
            padding: EdgeInsets.zero,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const CategoryScreen()),
            ),
            child: const ListTile(
              leading: Icon(Icons.category_outlined),
              title: Text('Kelola kategori'),
              trailing: Icon(Icons.chevron_right),
            ),
          ),
          const SizedBox(height: 12),
          CustomCard(
            padding: EdgeInsets.zero,
            onTap: () => _backup(context),
            child: const ListTile(
              leading: Icon(Icons.save_alt),
              title: Text('Cadangkan data'),
              subtitle: Text('Simpan semua data ke file JSON'),
            ),
          ),
          const SizedBox(height: 12),
          CustomCard(
            padding: EdgeInsets.zero,
            onTap: () => _restore(context),
            child: const ListTile(
              leading: Icon(Icons.restore),
              title: Text('Pulihkan data'),
              subtitle: Text('Ganti data dengan isi file cadangan'),
            ),
          ),
        ],
      ),
    );
  }
}
