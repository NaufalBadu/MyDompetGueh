import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'empty_state.dart';

/// Data gagal dibaca, dengan tombol untuk mencoba lagi.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: EmptyState(
        icon: Icons.error_outline,
        emoji: '😵',
        color: AppColors.softPink,
        title: 'Gagal memuat',
        message: 'Datamu tidak bisa dibaca. Coba lagi.',
        action: OutlinedButton(
          onPressed: onRetry,
          child: const Text('Coba lagi'),
        ),
      ),
    );
  }
}
