import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/empty_state.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../../transactions/screens/transaction_detail_screen.dart';
import '../../transactions/widgets/transaction_tile.dart';
import '../services/transaction_search.dart';

/// Transaksi periode aktif, dikelompokkan per tanggal, dengan pencarian.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _search = TextEditingController();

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
    final all = provider.transactions;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat')),
      body: all.isEmpty
          ? const EmptyState(
              icon: Icons.receipt_long,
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
                Expanded(child: _results(provider)),
              ],
            ),
    );
  }

  Widget _results(TransactionProvider provider) {
    final found = searchTransactions(
      provider.transactions,
      _search.text,
      categoryName: provider.categoryName,
    );
    if (found.isEmpty) {
      // Bisa digulir supaya tidak meluap saat papan ketik terbuka.
      return const SingleChildScrollView(
        child: EmptyState(
          icon: Icons.search_off,
          title: 'Tidak ditemukan',
          message: 'Coba kata atau nominal lain.',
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
              onTap: () => _openDetail(transaction.id),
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
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
}
