import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/empty_state.dart';
import '../models/bill.dart';
import '../providers/bill_provider.dart';
import 'bill_form_screen.dart';

/// Daftar tagihan periode aktif. Pembayaran menyusul di tahap 15.
class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<BillProvider>().load();
    });
  }

  void _openForm([Bill? bill]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BillFormScreen(bill: bill)),
    );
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
      body: bills.isEmpty
          ? const EmptyState(
              icon: Icons.event_note,
              title: 'Belum ada tagihan',
              message: 'Tagihan kos dan lainnya akan muncul di sini.',
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: bills.length,
              itemBuilder: (context, index) => _tile(bills[index]),
            ),
    );
  }

  Widget _tile(Bill bill) {
    final isPaid = bill.status == BillStatus.paid;
    final today = DateUtils.dateOnly(DateTime.now());
    final due = DateFormatter.pendek(bill.dueDate);

    final (note, color) = switch (bill.dueDate.compareTo(today)) {
      _ when isPaid => ('Lunas', AppColors.primary),
      < 0 => ('Lewat jatuh tempo, $due', AppColors.danger),
      0 => ('Jatuh tempo hari ini', AppColors.warning),
      _ => ('Jatuh tempo $due', AppColors.textSecondary),
    };

    return ListTile(
      // Tagihan lunas terikat transaksi, jadi tidak bisa diubah.
      onTap: isPaid ? null : () => _openForm(bill),
      leading: Icon(
        isPaid ? Icons.check_circle : Icons.event_note,
        color: color,
      ),
      title: Text(bill.name),
      subtitle: Text(note, style: TextStyle(color: color)),
      trailing: Text(
        CurrencyFormatter.format(bill.amount),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}
