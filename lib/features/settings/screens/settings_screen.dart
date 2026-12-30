import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/emoji_tile.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../navigation/main_navigation.dart';
import '../../bills/providers/bill_provider.dart';
import '../../online/screens/online_screen.dart';
import '../../online/services/session_store.dart';
import '../../onboarding/screens/setup_screen.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../services/backup_service.dart';
import '../services/csv_export.dart';
import '../services/data_reset_service.dart';
import '../services/file_service.dart';
import '../widgets/name_dialog.dart';
import '../widgets/notification_card.dart';
import '../widgets/restore_dialog.dart';
import '../widgets/wipe_dialog.dart';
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

  Future<void> _exportCsv(BuildContext context) async {
    final provider = context.read<TransactionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    void show(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));

    if (provider.allTransactions.isEmpty) {
      show('Belum ada transaksi untuk diekspor.');
      return;
    }
    try {
      final today = DateFormatter.keDatabase(DateTime.now());
      final saved = await const FileService().save(
        name: 'dompetkos-transaksi-$today.csv',
        mime: 'text/csv',
        content: transactionsToCsv(
          provider.allTransactions,
          categoryName: provider.categoryName,
        ),
      );
      if (saved) show('File CSV tersimpan.');
    } on MissingPluginException {
      show('Fitur ini hanya tersedia di Android.');
    } catch (_) {
      show('Gagal mengekspor data.');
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

      if (!await confirmRestore(context, data)) return;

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

  Future<void> _wipe(BuildContext context) async {
    final transactions = context.read<TransactionProvider>();
    final bills = context.read<BillProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final first = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: const Text('Hapus seluruh data?'),
        content: const Text(
          'Nama, periode, transaksi, tagihan, dan kategori buatanmu akan '
          'hilang dan tidak bisa dikembalikan, dan akun online akan keluar. '
          'Cadangkan dulu kalau masih diperlukan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Lanjut'),
          ),
        ],
      ),
    );
    if (first != true || !context.mounted) return;

    final second = await showDialog<bool>(
      context: context,
      builder: (_) => const WipeDialog(),
    );
    if (second != true) return;

    try {
      await DataResetService(DatabaseHelper.instance).wipe();
      // Pemakai berikutnya tidak boleh bisa membuka cadangan di server.
      await SessionStore.logout();
      // Supaya angka lama tidak sempat tampil lagi.
      await transactions.load();
      await bills.load();
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menghapus data.')),
      );
      return;
    }
    // Kembali ke pengaturan awal tanpa bisa mundur ke halaman lama.
    await navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const SetupScreen(nextPage: MainNavigation()),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<TransactionProvider>().userName;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: () => _editName(context),
            child: HeroCard(
              child: Row(
                children: [
                  EmojiTile(
                    name == null || name.isEmpty
                        ? '👤'
                        : name.characters.first.toUpperCase(),
                    color: Colors.white,
                    size: 52,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name ?? 'Belum ada nama',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Text('Profil, ketuk untuk mengubah nama'),
                      ],
                    ),
                  ),
                  const Icon(Icons.edit_outlined, color: Colors.white),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          CustomCard(
            padding: EdgeInsets.zero,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const CategoryScreen()),
            ),
            child: ListTile(
              leading: const EmojiTile('🗂️'),
              title: const Text('Kelola kategori'),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
          const SizedBox(height: 12),
          CustomCard(
            padding: EdgeInsets.zero,
            onTap: () => _backup(context),
            child: ListTile(
              leading: const EmojiTile('💾'),
              title: const Text('Cadangkan data'),
              subtitle: const Text('Simpan semua data ke file JSON'),
            ),
          ),
          const SizedBox(height: 12),
          CustomCard(
            padding: EdgeInsets.zero,
            onTap: () => _exportCsv(context),
            child: ListTile(
              leading: const EmojiTile('📊'),
              title: const Text('Ekspor CSV'),
              subtitle: const Text('Semua transaksi, untuk dibuka di spreadsheet'),
            ),
          ),
          const SizedBox(height: 12),
          CustomCard(
            padding: EdgeInsets.zero,
            onTap: () => _restore(context),
            child: ListTile(
              leading: const EmojiTile('♻️'),
              title: const Text('Pulihkan data'),
              subtitle: const Text('Ganti data dengan isi file cadangan'),
            ),
          ),
          const SizedBox(height: 12),
          CustomCard(
            padding: EdgeInsets.zero,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const OnlineScreen()),
            ),
            child: ListTile(
              leading: const EmojiTile('☁️'),
              title: const Text('Cadangan online'),
              subtitle: const Text('Simpan dan pulihkan lewat server'),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
          const SizedBox(height: 12),
          CustomCard(
            padding: EdgeInsets.zero,
            child: ValueListenableBuilder<bool>(
              valueListenable: ThemeController.isDark,
              builder: (context, isDark, _) => SwitchListTile(
                secondary: const EmojiTile('🌙'),
                title: const Text('Mode gelap'),
                value: isDark,
                onChanged: ThemeController.setDark,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const NotificationCard(),
          const SizedBox(height: 24),
          CustomCard(
            padding: EdgeInsets.zero,
            onTap: () => _wipe(context),
            child: ListTile(
              leading: EmojiTile('🗑️', color: AppColors.softPink),
              title: Text(
                'Hapus seluruh data',
                style: TextStyle(color: AppColors.danger),
              ),
              subtitle: const Text('Mulai lagi dari pengaturan awal'),
            ),
          ),
        ],
      ),
    );
  }
}
