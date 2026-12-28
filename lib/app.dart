import 'package:flutter/material.dart';

import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/currency_formatter.dart';
import 'core/widgets/custom_button.dart';
import 'core/widgets/custom_card.dart';
import 'core/widgets/custom_input.dart';
import 'core/widgets/empty_state.dart';
import 'features/onboarding/screens/onboarding_screen.dart';

class DompetKosApp extends StatelessWidget {
  const DompetKosApp({super.key, required this.showOnboarding});

  final bool showOnboarding;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DompetKos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: showOnboarding
          ? const OnboardingScreen(nextPage: _ThemePreview())
          : const _ThemePreview(),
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
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Contoh saldo', style: text.titleMedium),
                const SizedBox(height: 8),
                Text(
                  CurrencyFormatter.format(1500000),
                  style: text.headlineMedium,
                ),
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
          const SizedBox(height: 16),
          CustomInput(
            label: 'Nominal',
            prefixText: 'Rp ',
            keyboardType: TextInputType.number,
            inputFormatters: [RupiahInputFormatter()],
          ),
          const SizedBox(height: 16),
          CustomButton(label: 'Simpan', icon: Icons.check, onPressed: () {}),
          const SizedBox(height: 12),
          CustomButton(label: 'Hapus', isDanger: true, onPressed: () {}),
          const EmptyState(
            icon: Icons.receipt_long,
            title: 'Belum ada transaksi',
            message: 'Transaksi yang kamu catat akan muncul di sini.',
          ),
        ],
      ),
    );
  }
}
