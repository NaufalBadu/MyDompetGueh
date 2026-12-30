import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/category_emoji.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/transaction_type.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_button.dart';
import '../../bills/providers/bill_provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import 'add_transaction_screen.dart';

/// Rincian satu transaksi, dengan tombol edit dan hapus.
class TransactionDetailScreen extends StatefulWidget {
  const TransactionDetailScreen({super.key, required this.id});

  final String id;

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  bool _isDeleting = false;

  void _edit(TransactionModel transaction) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddTransactionScreen(transaction: transaction),
      ),
    );
  }

  Future<void> _delete(TransactionModel transaction) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Hapus transaksi?'),
        content: Text(
          transaction.billId == null
              ? 'Saldo akan dihitung ulang. Data tidak bisa dikembalikan.'
              : 'Tagihannya akan kembali berstatus belum dibayar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      final transactions = context.read<TransactionProvider>();
      final bills =
          transaction.billId == null ? null : context.read<BillProvider>();
      await transactions.delete(transaction.id);
      // Tagihannya kembali belum dibayar.
      await bills?.load();
    } catch (_) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus, coba lagi.')),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Transaksi dihapus.')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final transaction = provider.find(widget.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Transaksi')),
      // Null sesaat setelah dihapus, sebelum halaman ditutup.
      body: transaction == null
          ? const SizedBox()
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  HeroCard(
                    child: Column(
                      children: [
                        Text(
                          categoryEmoji(
                            provider.categoryName(transaction.categoryId),
                          ),
                          style: const TextStyle(fontSize: 40),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            CurrencyFormatter.format(transaction.amount),
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _row(
                    'Jenis',
                    transaction.type == TransactionType.income
                        ? 'Pemasukan'
                        : 'Pengeluaran',
                  ),
                  _row(
                    'Kategori',
                    provider.categoryName(transaction.categoryId),
                  ),
                  _row('Tanggal', DateFormatter.panjang(transaction.date)),
                  _row('Catatan', transaction.note ?? '-'),
                  const SizedBox(height: 24),
                  CustomButton(
                    label: 'Edit',
                    icon: Icons.edit_outlined,
                    onPressed: () => _edit(transaction),
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    label: 'Hapus',
                    icon: Icons.delete_outline,
                    isDanger: true,
                    isLoading: _isDeleting,
                    onPressed: () => _delete(transaction),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _row(String label, String value) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          label,
          style: TextStyle(color: AppColors.textSecondary),
        ),
        subtitle: Text(value, style: Theme.of(context).textTheme.bodyLarge),
      );
}
