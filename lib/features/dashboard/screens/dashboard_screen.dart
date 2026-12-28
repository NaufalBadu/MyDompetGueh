import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

/// Sementara kosong, diisi saat membangun beranda.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DompetKos')),
      body: const EmptyState(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Beranda segera hadir',
        message: 'Saldo dan jatah harianmu akan tampil di sini.',
      ),
    );
  }
}
