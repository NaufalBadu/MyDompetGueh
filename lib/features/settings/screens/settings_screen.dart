import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

/// Sementara kosong, diisi saat membangun pengaturan.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: const EmptyState(
        icon: Icons.settings_outlined,
        title: 'Pengaturan segera hadir',
        message: 'Kategori dan cadangan data akan diatur di sini.',
      ),
    );
  }
}
