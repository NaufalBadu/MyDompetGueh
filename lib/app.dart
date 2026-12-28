import 'package:flutter/material.dart';

import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';

class DompetKosApp extends StatelessWidget {
  const DompetKosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DompetKos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const _ThemePreview(),
    );
  }
}

/// Halaman sementara untuk mengecek warna dan font.
class _ThemePreview extends StatelessWidget {
  const _ThemePreview();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('DompetKos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Contoh saldo', style: text.titleMedium),
                  const SizedBox(height: 8),
                  Text('Rp1.500.000', style: text.headlineMedium),
                  const SizedBox(height: 12),
                  const Text('Aman', style: TextStyle(color: AppColors.primary)),
                  const Text(
                    'Mendekati batas',
                    style: TextStyle(color: AppColors.warning),
                  ),
                  const Text('Boros', style: TextStyle(color: AppColors.danger)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const TextField(decoration: InputDecoration(labelText: 'Nominal')),
          const SizedBox(height: 16),
          FilledButton(onPressed: () {}, child: const Text('Simpan')),
        ],
      ),
    );
  }
}
