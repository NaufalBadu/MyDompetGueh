import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../services/period_comparison.dart';

/// Periode ini dibanding periode sebelumnya.
class ComparisonView extends StatelessWidget {
  const ComparisonView({super.key, required this.comparison});

  final PeriodComparison comparison;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: AppColors.textSecondary);
    final change = comparison.changePercent;
    final (message, color) = switch (change) {
      null => (
          'Periode lalu tidak punya pengeluaran untuk dibandingkan.',
          AppColors.soft,
        ),
      0 => ('Pengeluaran harianmu hampir sama.', AppColors.soft),
      > 0 => ('Lebih boros $change% dari periode lalu 👀', AppColors.softPink),
      _ => (
          'Lebih hemat ${-change}% dari periode lalu 🎉',
          AppColors.softMint,
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            message,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 12),
        _period(
          'Periode ini',
          comparison.currentExpense,
          comparison.currentDays,
          comparison.currentAverage,
        ),
        const SizedBox(height: 12),
        _period(
          'Periode lalu',
          comparison.previousExpense,
          comparison.previousDays,
          comparison.previousAverage,
        ),
        if (comparison.currentDays < 3) ...[
          const SizedBox(height: 12),
          Text(
            'Periode ini baru berjalan, angkanya masih bisa banyak berubah.',
            style: muted,
          ),
        ],
      ],
    );
  }

  Widget _period(String label, int total, int days, int average) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label ($days hari)'),
          Text(
            'Total ${CurrencyFormatter.format(total)}, '
            'rata-rata ${CurrencyFormatter.format(average)} per hari',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      );
}
