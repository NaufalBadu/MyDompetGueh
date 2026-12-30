import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/transaction_type.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../statistics/services/category_stats.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../../transactions/screens/transaction_detail_screen.dart';
import '../../transactions/widgets/transaction_tile.dart';
import '../services/month_grid.dart';

/// Transaksi semua periode per tanggal.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.today});

  /// Hanya diisi saat testing.
  final DateTime? today;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final DateTime _today =
      DateUtils.dateOnly(widget.today ?? DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);
  late DateTime _selected = _today;

  void _changeMonth(int step) {
    setState(() {
      _month = DateTime(_month.year, _month.month + step);
      // Bulan ini memilih hari ini, bulan lain memilih tanggal 1.
      _selected = DateUtils.isSameMonth(_month, _today) ? _today : _month;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final byDay = <DateTime, List<TransactionModel>>{};
    for (final t in provider.allTransactions) {
      byDay.putIfAbsent(DateUtils.dateOnly(t.date), () => []).add(t);
    }
    final selected = byDay[_selected] ?? const [];
    final cells = monthGrid(_month);
    final muted = TextStyle(color: AppColors.textSecondary);

    return Scaffold(
      appBar: AppBar(title: const Text('Kalender keuangan')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Bulan sebelumnya',
                        onPressed: () => _changeMonth(-1),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Text(
                          DateFormat('MMMM yyyy', 'id_ID').format(_month),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Bulan berikutnya',
                        onPressed: () => _changeMonth(1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            for (final name in const [
                              'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min',
                            ])
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(name, style: muted),
                                ),
                              ),
                          ],
                        ),
                        for (var week = 0; week < cells.length; week += 7)
                          Row(
                            children: [
                              for (final date in cells.sublist(week, week + 7))
                                Expanded(
                                  child: date == null
                                      ? const SizedBox.shrink()
                                      : _day(date, byDay[date] ?? const []),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormatter.panjang(_selected),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                if (selected.isEmpty)
                  Text('Tidak ada transaksi.', style: muted)
                else
                  Text(
                    'Masuk ${CurrencyFormatter.format(totalByType(selected, TransactionType.income))}, '
                    'keluar ${CurrencyFormatter.format(totalByType(selected, TransactionType.expense))}',
                    style: muted,
                  ),
              ],
            ),
          ),
          for (final t in selected)
            TransactionTile(
              transaction: t,
              categoryName: provider.categoryName(t.categoryId),
              subtitle: t.note,
              showDate: false,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              // Periode lama hanya bisa dilihat.
              onTap: t.periodId == provider.period?.id
                  ? () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TransactionDetailScreen(id: t.id),
                        ),
                      )
                  : null,
            ),
        ],
      ),
    );
  }

  /// Titik hijau untuk pemasukan, merah untuk pengeluaran.
  Widget _day(DateTime date, List<TransactionModel> transactions) {
    final isSelected = date == _selected;

    Widget dot(TransactionType type, Color color) =>
        transactions.any((t) => t.type == type)
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Icon(
                  Icons.circle,
                  size: 6,
                  // Warna titik tidak terbaca di atas ungu.
                  color: isSelected ? AppColors.background : color,
                ),
              )
            : const SizedBox.shrink();

    return InkWell(
      key: ValueKey(date),
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _selected = date),
      child: Container(
        height: MediaQuery.textScalerOf(context).scale(20) + 28,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : null,
          borderRadius: BorderRadius.circular(12),
          border: date == _today
              ? Border.all(color: AppColors.primary)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${date.day}',
                style: isSelected
                    ? TextStyle(
                        color: AppColors.background,
                        fontWeight: FontWeight.w700,
                      )
                    : null,
              ),
            ),
            SizedBox(
              height: 8,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  dot(TransactionType.income, AppColors.success),
                  dot(TransactionType.expense, AppColors.danger),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
