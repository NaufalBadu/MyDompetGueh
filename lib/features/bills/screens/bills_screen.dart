import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

/// Sementara kosong, diisi saat membangun tagihan.
class BillsScreen extends StatelessWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tagihan')),
      body: const EmptyState(
        icon: Icons.event_note,
        title: 'Belum ada tagihan',
        message: 'Tagihan kos dan lainnya akan muncul di sini.',
      ),
    );
  }
}
