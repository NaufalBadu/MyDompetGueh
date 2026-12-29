import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/transaction_type.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../services/category_stats.dart';
import '../widgets/category_chart.dart';

/// Ringkasan dan grafik kategori periode berjalan.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    // Sumbernya sama dengan Riwayat tanpa filter, jadi angkanya pasti cocok.
    final transactions = provider.transactions;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: transactions.isEmpty
          ? const EmptyState(
              icon: Icons.bar_chart,
              title: 'Belum ada data',
              message: 'Grafik pengeluaranmu akan tampil di sini.',
            )
          : _content(context, provider),
    );
  }

  Widget _content(BuildContext context, TransactionProvider provider) {
    final text = Theme.of(context).textTheme;
    final period = provider.period;
    final transactions = provider.transactions;
    final income = totalByType(transactions, TransactionType.income);
    final expense = totalByType(transactions, TransactionType.expense);
    final totals = totalsByCategory(transactions, TransactionType.expense);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (period != null) ...[
          Text(
            'Periode sejak ${DateFormatter.panjang(period.startDate)}',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
        ],
        CustomCard(
          child: Column(
            children: [
              _row('Pemasukan', income, AppColors.primary),
              const SizedBox(height: 8),
              _row('Pengeluaran', expense, AppColors.danger),
              const Divider(height: 24),
              _row(
                'Selisih',
                income - expense,
                income < expense ? AppColors.danger : AppColors.textPrimary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CustomCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Pengeluaran per kategori', style: text.titleMedium),
              const SizedBox(height: 16),
              if (totals.isEmpty)
                const Text(
                  'Belum ada pengeluaran di periode ini.',
                  style: TextStyle(color: AppColors.textSecondary),
                )
              else
                CategoryChart(
                  totals: totals,
                  categories: provider.allCategories,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String label, int amount, Color color) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            CurrencyFormatter.format(amount),
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      );
}
