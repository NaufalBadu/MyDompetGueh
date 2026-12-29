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
    const muted = TextStyle(color: AppColors.textSecondary);
    final change = comparison.changePercent;
    final (message, color) = switch (change) {
      null => (
          'Periode lalu tidak punya pengeluaran untuk dibandingkan.',
          AppColors.textSecondary,
        ),
      0 => ('Rata-rata harian hampir sama.', AppColors.textPrimary),
      > 0 => ('Rata-rata harian naik $change%.', AppColors.danger),
      _ => ('Rata-rata harian turun ${-change}%.', AppColors.primary),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message,
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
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
          const Text(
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
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      );
}
