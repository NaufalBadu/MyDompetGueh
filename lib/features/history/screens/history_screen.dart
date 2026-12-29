import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/empty_state.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../../transactions/screens/transaction_detail_screen.dart';
import '../../transactions/widgets/transaction_tile.dart';

/// Daftar transaksi periode aktif. Pencarian menyusul di tahap 18.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final transactions = provider.transactions;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat')),
      body: transactions.isEmpty
          ? const EmptyState(
              icon: Icons.receipt_long,
              title: 'Belum ada transaksi',
              message: 'Transaksi yang kamu catat akan muncul di sini.',
            )
          : ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                return TransactionTile(
                  transaction: transaction,
                  categoryName: provider.categoryName(transaction.categoryId),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          TransactionDetailScreen(id: transaction.id),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
