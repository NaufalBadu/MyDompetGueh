import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/hero_card.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/transaction_type.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../periods/models/period.dart';
import '../../periods/models/period_summary.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../services/category_stats.dart';
import '../services/daily_stats.dart';
import '../services/period_comparison.dart';
import '../widgets/category_chart.dart';
import '../widgets/comparison_view.dart';
import '../widgets/daily_chart.dart';

/// Ringkasan, grafik, dan perbandingan periode.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    // Sumbernya sama dengan Riwayat tanpa filter, jadi angkanya pasti cocok.
    final transactions = provider.transactions;
    // Periode baru yang masih kosong tetap bisa melihat periode lalu.
    final isEmpty = transactions.isEmpty && _previous(provider) == null;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: isEmpty
          ? const EmptyState(
              icon: Icons.bar_chart,
              emoji: '📊',
              title: 'Belum ada data',
              message: 'Grafik pengeluaranmu akan tampil di sini.',
            )
          : _content(context, provider),
    );
  }

  /// Periode terakhir yang sudah ditutup.
  Period? _previous(TransactionProvider provider) {
    for (final period in provider.periods) {
      if (period.status == PeriodStatus.completed) return period;
    }
    return null;
  }

  Widget _daily(TransactionProvider provider) {
    final period = provider.period;
    if (period == null) return const SizedBox.shrink();

    final days = dailyExpenses(
      provider.transactions,
      start: period.startDate,
      today: DateTime.now(),
    );
    if (days.every((d) => d.amount == 0)) {
      return Text(
        'Belum ada pengeluaran dalam 7 hari terakhir.',
        style: TextStyle(color: AppColors.textSecondary),
      );
    }
    return DailyChart(days: days);
  }

  Widget _comparison(TransactionProvider provider) {
    final period = provider.period;
    final previous = _previous(provider);
    if (period == null || previous == null) {
      return Text(
        'Perbandingan muncul setelah kamu menutup satu periode.',
        style: TextStyle(color: AppColors.textSecondary),
      );
    }

    final old = PeriodSummary(previous, provider.allTransactions);
    // Periode lama berakhir saat periode ini dimulai. Hari yang di bawah satu
    // dibulatkan jadi satu oleh PeriodComparison.
    return ComparisonView(
      comparison: PeriodComparison(
        currentExpense:
            totalByType(provider.transactions, TransactionType.expense),
        currentDays: period.daysElapsed(DateTime.now()),
        previousExpense: old.expense,
        previousDays: DateUtils.dateOnly(period.startDate)
            .difference(DateUtils.dateOnly(previous.startDate))
            .inDays,
      ),
    );
  }

  Widget _section(BuildContext context, String title, Widget child) =>
      CustomCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            child,
          ],
        ),
      );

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
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
        ],
        HeroCard(
          child: HeroAmount(
            label: 'Total pengeluaran',
            value: CurrencyFormatter.format(expense),
          ),
        ),
        const SizedBox(height: 16),
        CustomCard(
          child: Column(
            children: [
              _row('Pemasukan', income, AppColors.success),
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
                Text(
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
        const SizedBox(height: 16),
        _section(context, 'Pengeluaran 7 hari terakhir', _daily(provider)),
        const SizedBox(height: 16),
        _section(context, 'Dibanding periode lalu', _comparison(provider)),
      ],
    );
  }

  Widget _row(String label, int amount, Color color) => SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          children: [
            Text(label),
            Text(
              CurrencyFormatter.format(amount),
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
}
