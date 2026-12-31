import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/emoji_tile.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_card.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../../transactions/widgets/transaction_tile.dart';
import '../models/period.dart';
import '../models/period_summary.dart';

String _range(Period period) =>
    '${DateFormatter.pendek(period.startDate)} - '
    '${DateFormatter.pendek(period.expectedEndDate)}';

/// Daftar semua periode, terbaru di atas. Hanya untuk dilihat.
class PeriodHistoryScreen extends StatelessWidget {
  const PeriodHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final periods = provider.periods;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat periode')),
      body: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: periods.length,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          return PeriodCard(
            summary: PeriodSummary(periods[index], provider.allTransactions),
          );
        },
      ),
    );
  }
}

/// Satu periode secara ringkas. Ketuk untuk melihat rinciannya.
class PeriodCard extends StatelessWidget {
  const PeriodCard({super.key, required this.summary});

  final PeriodSummary summary;

  @override
  Widget build(BuildContext context) {
    final isActive = summary.period.status == PeriodStatus.active;
    final balance = CurrencyFormatter.format(summary.finalBalance);

    return CustomCard(
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PeriodDetailScreen(period: summary.period),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _range(summary.period),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              isActive
                  ? 'Sedang berjalan · saldo $balance'
                  : 'Selesai · saldo akhir $balance',
              style: TextStyle(
                fontSize: 12,
                color:
                    isActive ? AppColors.success : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ringkasan dan transaksi satu periode, tanpa tombol ubah atau hapus.
class PeriodDetailScreen extends StatelessWidget {
  const PeriodDetailScreen({super.key, required this.period});

  final Period period;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final summary = PeriodSummary(period, provider.allTransactions);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Periode')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          CustomCard(child: _SummaryView(summary: summary)),
          const SizedBox(height: 16),
          if (summary.transactions.isEmpty)
            const Text('Tidak ada transaksi di periode ini.'),
          for (final transaction in summary.transactions)
            TransactionTile(
              transaction: transaction,
              categoryName: provider.categoryName(transaction.categoryId),
            ),
        ],
      ),
    );
  }
}

class _SummaryView extends StatelessWidget {
  const _SummaryView({required this.summary});

  final PeriodSummary summary;

  @override
  Widget build(BuildContext context) {
    final isActive = summary.period.status == PeriodStatus.active;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            EmojiTile(
              isActive ? '🗓️' : '✅',
              color: isActive ? null : AppColors.softMint,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _range(summary.period),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    isActive ? 'Sedang berjalan' : 'Selesai',
                    style: TextStyle(
                      color: isActive
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _row('Saldo awal', summary.period.initialBalance),
        _row('Pemasukan', summary.income),
        _row('Pengeluaran', summary.expense),
        _row(isActive ? 'Saldo saat ini' : 'Saldo akhir', summary.finalBalance),
      ],
    );
  }

  Widget _row(String label, int amount) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(label),
              Text(CurrencyFormatter.format(amount)),
            ],
          ),
        ),
      );
}
