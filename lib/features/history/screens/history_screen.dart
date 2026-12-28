import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

/// Sementara kosong, diisi saat membangun riwayat.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat')),
      body: const EmptyState(
        icon: Icons.receipt_long,
        title: 'Belum ada transaksi',
        message: 'Transaksi yang kamu catat akan muncul di sini.',
      ),
    );
  }
}
