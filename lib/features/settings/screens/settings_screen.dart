import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/custom_card.dart';
import '../../transactions/providers/transaction_provider.dart';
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
        ],
      ),
    );
  }
}
