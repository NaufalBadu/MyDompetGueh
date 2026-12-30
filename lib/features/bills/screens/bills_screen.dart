import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/emoji_tile.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../models/bill.dart';
import '../providers/bill_provider.dart';
import 'bill_form_screen.dart';

/// Daftar tagihan periode aktif dan pembayarannya.
class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  bool _isPaying = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  bool _failed = false;

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      await context.read<BillProvider>().load();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _openForm([Bill? bill]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BillFormScreen(bill: bill)),
    );
  }

  Future<void> _pay(Bill bill) async {
    if (_isPaying) return;
    final balance = context.read<TransactionProvider>().balance;
    final isShort = balance != null && balance < bill.amount;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Bayar tagihan?'),
        content: Text(
          '${bill.name} sebesar ${CurrencyFormatter.format(bill.amount)} '
          'akan dicatat sebagai pengeluaran.'
          '${isShort ? '\n\nSaldo tidak cukup dan akan menjadi minus.' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Bayar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final bills = context.read<BillProvider>();
    final transactions = context.read<TransactionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isPaying = true);
    var message = '${bill.name} sudah lunas.';
    try {
      await bills.pay(bill);
      await transactions.load();
    } catch (_) {
      message = 'Gagal membayar, coba lagi.';
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
    if (mounted) setState(() => _isPaying = false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BillProvider>();
    final bills = provider.bills;

    return Scaffold(
      appBar: AppBar(title: const Text('Tagihan')),
      floatingActionButton: provider.period == null
          ? null
          : FloatingActionButton.extended(
              // Harus beda dari tombol di Beranda, keduanya hidup bersamaan.
              heroTag: 'tambah_tagihan',
              onPressed: _openForm,
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            ),
      body: _failed && bills.isEmpty
          ? ErrorState(onRetry: _load)
          : bills.isEmpty
          ? const EmptyState(
              icon: Icons.event_note,
              emoji: '🧾',
              title: 'Belum ada tagihan',
              message: 'Tagihan kos dan lainnya akan muncul di sini.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              // Baris pertama adalah ringkasan.
              itemCount: bills.length + 1,
              itemBuilder: (context, index) =>
                  index == 0 ? _summary(bills) : _tile(bills[index - 1]),
            ),
    );
  }

  Widget _summary(List<Bill> bills) {
    final unpaid = bills.where((b) => b.status == BillStatus.unpaid);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: HeroCard(
        child: HeroAmount(
          label: '${unpaid.length} tagihan belum dibayar',
          value: CurrencyFormatter.format(
            unpaid.fold(0, (total, b) => total + b.amount),
          ),
        ),
      ),
    );
  }

  Widget _tile(Bill bill) {
    final isPaid = bill.status == BillStatus.paid;
    final today = DateUtils.dateOnly(DateTime.now());
    final due = DateFormatter.pendek(bill.dueDate);

    final (note, color) = switch (bill.dueDate.compareTo(today)) {
      _ when isPaid => ('Lunas', AppColors.success),
      < 0 => ('Lewat jatuh tempo, $due', AppColors.danger),
      0 => ('Jatuh tempo hari ini', AppColors.warning),
      _ => ('Jatuh tempo $due', AppColors.textSecondary),
    };

    final tile = ListTile(
      // Tagihan lunas terikat transaksi, jadi tidak bisa diubah.
      onTap: isPaid ? null : () => _openForm(bill),
      leading: EmojiTile(
        isPaid ? '✅' : '🧾',
        color: isPaid ? AppColors.softMint : AppColors.softPeach,
      ),
      title: Text(bill.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            CurrencyFormatter.format(bill.amount),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(note, style: TextStyle(color: color)),
        ],
      ),
      trailing: isPaid
          ? null
          : OutlinedButton(
              onPressed: _isPaying ? null : () => _pay(bill),
              child: const Text('Bayar'),
            ),
    );

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: tile,
    );
  }
}
