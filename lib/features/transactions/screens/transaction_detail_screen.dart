import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/category_emoji.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/transaction_type.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/form_body.dart';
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
    final confirmed = await showConfirm(
      context,
      emoji: '🗑️',
      title: 'Hapus transaksi?',
      message: transaction.billId == null
          ? 'Saldo akan dihitung ulang. Data tidak bisa dikembalikan.'
          : 'Tagihannya akan kembali berstatus belum dibayar.',
      action: 'Hapus',
      danger: true,
    );
    if (!confirmed || !mounted) return;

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
      appBar: AppBar(title: const Text('Detail')),
      // Null sesaat setelah dihapus, sebelum halaman ditutup.
      body: transaction == null
          ? const SizedBox()
          : _body(provider, transaction),
    );
  }

  Widget _body(TransactionProvider provider, TransactionModel transaction) {
    final category = provider.categoryName(transaction.categoryId);
    final isIncome = transaction.type == TransactionType.income;

    return FormBody(
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomButton(
            label: 'Edit',
            icon: Icons.edit_outlined,
            onPressed: () => _edit(transaction),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: AppColors.danger,
              side: BorderSide(color: AppColors.danger),
            ),
            onPressed: _isDeleting ? null : () => _delete(transaction),
            child: const Text('Hapus'),
          ),
        ],
      ),
      children: [
        HeroCard(
          child: Column(
            children: [
              Text(
                categoryEmoji(category),
                style: const TextStyle(fontSize: 40),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${isIncome ? '+' : '-'}'
                  '${CurrencyFormatter.format(transaction.amount)}',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(category),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CustomCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              _row('Jenis', isIncome ? 'Pemasukan' : 'Pengeluaran'),
              _row('Tanggal', DateFormatter.panjang(transaction.date)),
              _row('Catatan', transaction.note ?? '-'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
}
