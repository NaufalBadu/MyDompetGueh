import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

/// Sementara kosong, diisi saat membangun statistik.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: const EmptyState(
        icon: Icons.bar_chart,
        title: 'Belum ada data',
        message: 'Grafik pengeluaranmu akan tampil di sini.',
      ),
    );
  }
}
