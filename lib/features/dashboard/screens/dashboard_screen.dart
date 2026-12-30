import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/transaction_type.dart';
import '../../../core/utils/budget_calculator.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/greeting.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/error_state.dart';
import '../../bills/models/bill.dart';
import '../../bills/providers/bill_provider.dart';
import '../../debts/screens/debts_screen.dart';
import '../../periods/models/period.dart';
import '../../periods/screens/new_period_screen.dart';
import '../../savings/screens/savings_screen.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../../transactions/screens/add_transaction_screen.dart';
import '../../transactions/screens/transaction_detail_screen.dart';
import '../../transactions/widgets/transaction_tile.dart';
import '../widgets/limit_card.dart';

/// Saldo, jatah harian, status boros, sisa hari, dan transaksi terakhir.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _recentCount = 5;

  @override
  void initState() {
    super.initState();
    // Dimuat setelah frame pertama karena load() memberi tahu pendengar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  bool _failed = false;

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      await context.read<TransactionProvider>().load();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _openAdd() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AddTransactionScreen()),
    );
  }

  void _openDetail(String id) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionDetailScreen(id: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final balance = provider.balance;
    final period = provider.period;
    final recent = provider.transactions.take(_recentCount);
    final billProvider = context.watch<BillProvider>();
    final unpaidBills = billProvider.bills
        .where((bill) => bill.status == BillStatus.unpaid)
        .fold(0, (total, bill) => total + bill.amount);
    // Pembayaran tagihan tidak dihitung sebagai belanja harian.
    final spending = provider.transactions.where(
      (t) => t.type == TransactionType.expense && t.billId == null,
    );
    final spent = spending.fold(0, (total, t) => total + t.amount);
    final spentToday = spending
        .where((t) => DateUtils.isSameDay(t.date, DateTime.now()))
        .fold(0, (total, t) => total + t.amount);
    final text = Theme.of(context).textTheme;
    final warnings = provider.limits.where((l) => l.needsWarning).toList();

    return Scaffold(
      appBar: AppBar(
        // Nama aplikasi dipakai selama nama pengguna belum ada.
        title: provider.userName == null
            ? const Text('DompetKos')
            : _Greeting(name: provider.userName!),
        actions: [
          IconButton(
            tooltip: 'Patungan dan utang',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const DebtsScreen()),
            ),
            icon: const Icon(Icons.handshake_outlined),
          ),
          IconButton(
            tooltip: 'Target tabungan',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SavingsScreen()),
            ),
            icon: const Icon(Icons.savings_outlined),
          ),
        ],
      ),
      floatingActionButton: balance == null
          ? null
          : FloatingActionButton.extended(
              heroTag: 'tambah_transaksi',
              onPressed: _openAdd,
              icon: const Icon(Icons.add),
              label: const Text('Transaksi'),
            ),
      body: balance == null
          ? _failed
              ? ErrorState(onRetry: _load)
              : const Center(child: CircularProgressIndicator())
          : ListView(
              // Ruang bawah supaya baris terakhir tidak tertutup tombol.
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
              children: [
                CustomCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Saldo saat ini',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        CurrencyFormatter.format(balance),
                        style: text.headlineMedium?.copyWith(
                          color: balance < 0 ? AppColors.danger : null,
                        ),
                      ),
                    ],
                  ),
                ),
                if (period != null) ...[
                  const SizedBox(height: 16),
                  // Menunggu tagihan dimuat supaya angkanya tidak keliru.
                  if (billProvider.period != null) ...[
                    _AllowanceCard(
                      safeFunds: BudgetCalculator.safeFunds(
                        balance: balance,
                        unpaidBills: unpaidBills,
                      ),
                      unpaidBills: unpaidBills,
                      spentToday: spentToday,
                      daysLeft: period.daysLeft(DateTime.now()),
                    ),
                    const SizedBox(height: 16),
                    _StatusCard(
                      safeFunds: BudgetCalculator.safeFunds(
                        balance: balance,
                        unpaidBills: unpaidBills,
                      ),
                      spent: spent,
                      spentToday: spentToday,
                      daysElapsed: period.daysElapsed(DateTime.now()),
                      daysLeft: period.daysLeft(DateTime.now()),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _DaysLeftCard(period: period),
                ],
                if (warnings.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  LimitCard(limits: warnings),
                ],
                const SizedBox(height: 24),
                Text('Transaksi terakhir', style: text.titleMedium),
                const SizedBox(height: 8),
                if (recent.isEmpty)
                  Text(
                    'Belum ada transaksi. Tekan tombol Transaksi untuk mencatat.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                for (final transaction in recent)
                  TransactionTile(
                    transaction: transaction,
                    categoryName:
                        provider.categoryName(transaction.categoryId),
                    onTap: () => _openDetail(transaction.id),
                  ),
              ],
            ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting(DateTime.now()),
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        Text(
          'Hai, $name! 👋',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    );
  }
}

class _DaysLeftCard extends StatelessWidget {
  const _DaysLeftCard({required this.period});

  final Period period;

  @override
  Widget build(BuildContext context) {
    final days = period.daysLeft(DateTime.now());
    final title = switch (days) {
      > 0 => '$days hari lagi',
      0 => 'Hari ini',
      _ => 'Lewat ${-days} hari',
    };

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kiriman berikutnya',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(DateFormatter.panjang(period.expectedEndDate)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NewPeriodScreen(),
              ),
            ),
            icon: const Icon(Icons.autorenew),
            label: const Text('Mulai periode baru'),
          ),
        ],
      ),
    );
  }
}

class _AllowanceCard extends StatelessWidget {
  const _AllowanceCard({
    required this.safeFunds,
    required this.unpaidBills,
    required this.spentToday,
    required this.daysLeft,
  });

  final int safeFunds;
  final int unpaidBills;
  final int spentToday;
  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final allowance = BudgetCalculator.dailyAllowance(
      safeFunds: safeFunds,
      spentToday: spentToday,
      daysLeft: daysLeft,
    );
    final muted = TextStyle(color: AppColors.textSecondary);

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Jatah harian', style: muted),
          const SizedBox(height: 8),
          Text(
            CurrencyFormatter.format(allowance),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: safeFunds > 0 ? AppColors.primary : AppColors.danger,
                ),
          ),
          const SizedBox(height: 12),
          Text('Dana aman ${CurrencyFormatter.format(safeFunds)}'),
          Text(
            'Tagihan belum dibayar ${CurrencyFormatter.format(unpaidBills)}',
            style: muted,
          ),
          if (safeFunds < 0) ...[
            const SizedBox(height: 8),
            Text(
              'Uangmu kurang ${CurrencyFormatter.format(-safeFunds)} '
              'untuk membayar semua tagihan.',
              style: TextStyle(color: AppColors.danger),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.safeFunds,
    required this.spent,
    required this.spentToday,
    required this.daysElapsed,
    required this.daysLeft,
  });

  final int safeFunds;
  final int spent;
  final int spentToday;
  final int daysElapsed;
  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final status = BudgetCalculator.status(
      safeFunds: safeFunds,
      spent: spent,
      spentToday: spentToday,
      daysElapsed: daysElapsed,
      daysLeft: daysLeft,
    );
    final (title, icon, color) = switch (status) {
      SpendingStatus.safe => (
          'Aman',
          Icons.check_circle_outline,
          AppColors.primary,
        ),
      SpendingStatus.warning => (
          'Waspada',
          Icons.warning_amber,
          AppColors.warning,
        ),
      SpendingStatus.danger => (
          'Boros',
          Icons.error_outline,
          AppColors.danger,
        ),
    };
    final average = BudgetCalculator.averageDaily(
      spent: spent,
      daysElapsed: daysElapsed,
    );
    final lasts = BudgetCalculator.daysMoneyLasts(
      safeFunds: safeFunds,
      spent: spent,
      daysElapsed: daysElapsed,
    );
    final prediction = switch (lasts) {
      _ when safeFunds <= 0 => 'Dana aman sudah habis.',
      null => 'Belum ada pengeluaran untuk diprediksi.',
      0 => 'Dana aman tidak cukup untuk sehari lagi.',
      > 365 => 'Uang diperkirakan bertahan lebih dari setahun.',
      _ => 'Uang diperkirakan bertahan $lasts hari.',
    };

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: color),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(prediction),
          Text(
            'Rata-rata ${CurrencyFormatter.format(average)} per hari',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          Text(
            'Belanja hari ini ${CurrencyFormatter.format(spentToday)}',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
