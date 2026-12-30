import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/transaction_type.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/pill_choice.dart';
import '../../calendar/screens/calendar_screen.dart';
import '../../periods/screens/period_history_screen.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../../transactions/screens/transaction_detail_screen.dart';
import '../../transactions/widgets/transaction_tile.dart';
import '../services/transaction_filter.dart';
import '../services/transaction_search.dart';
import '../widgets/filter_sheet.dart';

/// Transaksi per tanggal, dengan pencarian dan filter.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _search = TextEditingController();
  TransactionFilter _filter = const TransactionFilter();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openDetail(String id) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionDetailScreen(id: id),
      ),
    );
  }

  /// Kategori ikut dikosongkan karena terikat pada jenisnya.
  void _setType(TransactionType? type) => setState(
        () => _filter = TransactionFilter(
          type: type,
          from: _filter.from,
          to: _filter.to,
          periodId: _filter.periodId,
        ),
      );

  Future<void> _openFilter(TransactionProvider provider) async {
    FocusScope.of(context).unfocus();
    final result = await showModalBottomSheet<TransactionFilter>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FilterSheet(provider: provider, initial: _filter),
    );
    // Null kalau ditutup tanpa menerapkan.
    if (result == null || !mounted) return;
    setState(() => _filter = result);
  }

  String _dateLabel(DateTime date) {
    final today = DateUtils.dateOnly(DateTime.now());
    if (DateUtils.isSameDay(date, today)) return 'Hari ini';
    if (DateUtils.isSameDay(date, DateUtils.addDaysToDate(today, -1))) {
      return 'Kemarin';
    }
    return DateFormatter.panjang(date);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    // Belum ada apa-apa, dan tidak ada periode lama untuk dilihat.
    final isEmpty =
        provider.transactions.isEmpty && provider.periods.length <= 1;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat'),
        actions: [
          if (!isEmpty)
            IconButton(
              tooltip: 'Kalender keuangan',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CalendarScreen(),
                ),
              ),
              icon: const Icon(Icons.calendar_month),
            ),
          if (!isEmpty)
            IconButton(
              tooltip: 'Riwayat periode',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PeriodHistoryScreen(),
                ),
              ),
              icon: const Icon(Icons.history),
            ),
          if (!isEmpty)
            IconButton(
              tooltip: 'Filter',
              onPressed: () => _openFilter(provider),
              icon: Badge(
                isLabelVisible: _filter.count > 0,
                label: Text('${_filter.count}'),
                child: const Icon(Icons.filter_list),
              ),
            ),
        ],
      ),
      body: isEmpty
          ? const EmptyState(
              icon: Icons.receipt_long,
              emoji: '📒',
              title: 'Belum ada transaksi',
              message: 'Transaksi yang kamu catat akan muncul di sini.',
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Cari kategori, catatan, atau nominal',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Hapus pencarian',
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(_search.clear),
                            ),
                    ),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (label, type) in const [
                      ('Semua', null),
                      ('Pemasukan', TransactionType.income),
                      ('Pengeluaran', TransactionType.expense),
                    ])
                      PillChoice(
                        label: label,
                        selected: _filter.type == type,
                        onTap: () => _setType(type),
                      ),
                  ],
                ),
                if (_filter.count > 0)
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _filter = const TransactionFilter()),
                    icon: const Icon(Icons.filter_list_off),
                    label: Text('Reset ${_filter.count} filter'),
                  ),
                Expanded(child: _results(provider)),
              ],
            ),
    );
  }

  Widget _results(TransactionProvider provider) {
    final source = _filter.periodId == null
        ? provider.transactions
        : provider.allTransactions;
    final found = searchTransactions(
      _filter.apply(source),
      _search.text,
      categoryName: provider.categoryName,
    );
    if (found.isEmpty) {
      // Bisa digulir supaya tidak meluap saat papan ketik terbuka.
      return const SingleChildScrollView(
        child: EmptyState(
          icon: Icons.search_off,
          emoji: '🔍',
          title: 'Tidak ditemukan',
          message: 'Coba kata lain atau ubah filternya.',
        ),
      );
    }

    // Daftar sudah urut terbaru, jadi judul tanggal cukup disisipkan.
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: found.length,
      itemBuilder: (context, index) {
        final transaction = found[index];
        final isNewDate = index == 0 ||
            !DateUtils.isSameDay(found[index - 1].date, transaction.date);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isNewDate) _header(transaction),
            TransactionTile(
              transaction: transaction,
              categoryName: provider.categoryName(transaction.categoryId),
              subtitle: transaction.note,
              showDate: false,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              // Periode lama hanya bisa dilihat, datanya tidak diubah.
              onTap: transaction.periodId == provider.period?.id
                  ? () => _openDetail(transaction.id)
                  : null,
            ),
          ],
        );
      },
    );
  }

  Widget _header(TransactionModel transaction) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(
          _dateLabel(transaction.date),
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
}
