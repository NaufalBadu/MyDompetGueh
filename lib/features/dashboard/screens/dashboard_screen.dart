import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../calendar/screens/calendar_screen.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/emoji_tile.dart';
import '../../../core/widgets/appear.dart';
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
import '../widgets/quick_menu.dart';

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
    int totalOf(TransactionType type) => provider.transactions
        .where((t) => t.type == type)
        .fold(0, (total, t) => total + t.amount);
    final spentToday = spending
        .where((t) => DateUtils.isSameDay(t.date, DateTime.now()))
        .fold(0, (total, t) => total + t.amount);
    final text = Theme.of(context).textTheme;
    final warnings = provider.limits.where((l) => l.needsWarning).toList();

    final name = provider.userName;
    final safeFunds = balance == null
        ? 0
        : BudgetCalculator.safeFunds(
            balance: balance,
            unpaidBills: unpaidBills,
          );

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        // Nama aplikasi dipakai selama nama pengguna belum ada.
        title: name == null
            ? const Text('DompetKos')
            : _Greeting(name: name),
        actions: [
          if (name != null && name.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: EmojiTile(
                name.characters.first.toUpperCase(),
                color: AppColors.softPeach,
              ),
            ),
        ],
      ),
      body: balance == null
          ? _failed
              ? ErrorState(onRetry: _load)
              : const Center(child: CircularProgressIndicator())
          // Bukan ListView, supaya animasi muncul tidak terulang saat digulir.
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Appear(
                    order: 0,
                    child: _BalanceCard(
                      balance: balance,
                      income: totalOf(TransactionType.income),
                      expense: totalOf(TransactionType.expense),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Appear(order: 1, child: _quickMenu()),
                  // Menunggu tagihan dimuat supaya angkanya tidak keliru.
                  if (period != null && billProvider.period != null) ...[
                    const SizedBox(height: 16),
                    Appear(
                      order: 2,
                      child: _MoodCard(
                        safeFunds: safeFunds,
                        spent: spent,
                        spentToday: spentToday,
                        daysElapsed: period.daysElapsed(DateTime.now()),
                        daysLeft: period.daysLeft(DateTime.now()),
                      ),
                    ),
                  ],
                  if (period != null) ...[
                    const SizedBox(height: 16),
                    Appear(
                      order: 3,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (billProvider.period != null) ...[
                            Expanded(
                              child: _SafeFundsCard(
                                safeFunds: safeFunds,
                                unpaidBills: unpaidBills,
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(child: _DaysLeftCard(period: period)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _open(const NewPeriodScreen()),
                      icon: const Icon(Icons.autorenew),
                      label: const Text('Mulai periode baru'),
                    ),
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
                      'Belum ada transaksi. Tekan Catat untuk mencatat.',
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
            ),
    );
  }

  void _open(Widget page) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Widget _quickMenu() {
    final items = [
      ('➕', 'Catat', AppColors.soft, _openAdd),
      ('🐷', 'Tabungan', AppColors.softPeach, () => _open(const SavingsScreen())),
      ('🤝', 'Patungan', AppColors.softPink, () => _open(const DebtsScreen())),
      ('📅', 'Kalender', AppColors.softMint, () => _open(const CalendarScreen())),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (emoji, label, color, onTap) in items)
          Expanded(
            child: QuickMenuButton(
              emoji: emoji,
              label: label,
              color: color,
              onTap: onTap,
            ),
          ),
      ],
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
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.balance,
    required this.income,
    required this.expense,
  });

  final int balance;
  final int income;
  final int expense;

  @override
  Widget build(BuildContext context) {
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Angka bergerak naik atau turun setiap saldo berubah.
          TweenAnimationBuilder<double>(
            tween: Tween(end: balance.toDouble()),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOut,
            builder: (context, value, _) => HeroAmount(
              label: 'Saldo saat ini',
              value: CurrencyFormatter.format(value.round()),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _glass('Pemasukan', income)),
              const SizedBox(width: 12),
              Expanded(child: _glass('Pengeluaran', expense)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _glass(String label, int amount) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: const TextStyle(fontSize: 12)),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              CurrencyFormatter.format(amount),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kiriman berikutnya',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(DateFormatter.panjang(period.expectedEndDate)),
        ],
      ),
    );
  }
}

class _SafeFundsCard extends StatelessWidget {
  const _SafeFundsCard({required this.safeFunds, required this.unpaidBills});

  final int safeFunds;
  final int unpaidBills;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: AppColors.textSecondary);

    return CustomCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dana aman ${CurrencyFormatter.format(safeFunds)}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: safeFunds > 0 ? AppColors.success : AppColors.danger,
                ),
          ),
          const SizedBox(height: 6),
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

/// Pesan hemat, waspada, atau boros beserta jatah hari ini.
class _MoodCard extends StatelessWidget {
  const _MoodCard({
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
    final (emoji, title, background) = switch (status) {
      SpendingStatus.safe => (
          '🌱',
          'Aman, pertahankan!',
          AppColors.softMint,
        ),
      SpendingStatus.warning => (
          '👀',
          'Waspada, pelan-pelan',
          AppColors.softPeach,
        ),
      SpendingStatus.danger => ('🔥', 'Boros, rem dulu', AppColors.softPink),
    };
    final allowance = BudgetCalculator.dailyAllowance(
      safeFunds: safeFunds,
      spentToday: spentToday,
      daysLeft: daysLeft,
    );
    final left = allowance - spentToday;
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
    final muted = TextStyle(color: AppColors.textSecondary);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Emoji memantul setiap statusnya berganti.
          TweenAnimationBuilder<double>(
            key: ValueKey(status),
            tween: Tween(begin: 0.4, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Text(
              emoji,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(fontSize: 34),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Jatah hari ini ${CurrencyFormatter.format(allowance)}, '
                  '${left < 0 ? 'lewat' : 'masih'} '
                  '${CurrencyFormatter.format(left.abs())}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(prediction, style: muted),
                Text(
                  'Rata-rata ${CurrencyFormatter.format(average)} per hari',
                  style: muted,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
