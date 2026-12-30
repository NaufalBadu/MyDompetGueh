import 'package:flutter/material.dart';

import '../../../core/widgets/emoji_tile.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../models/debt.dart';
import '../repositories/debt_repository.dart';
import '../widgets/debt_dialog.dart';

/// Patungan dan utang teman. Terpisah dari saldo dan dana aman.
class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key, this.repository});

  /// Hanya diisi saat testing.
  final DebtRepository? repository;

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  late final _repository =
      widget.repository ?? DebtRepository(DatabaseHelper.instance);

  /// Null selama memuat.
  List<Debt>? _debts;

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool _failed = false;

  Future<void> _load() async {
    try {
      final debts = await _repository.getAll();
      if (!mounted) return;
      setState(() {
        _debts = debts;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _retry() {
    setState(() {
      _debts = null;
      _failed = false;
    });
    _load();
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      await _load();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan, coba lagi.')),
      );
    }
  }

  Future<void> _add({required bool isSplit}) async {
    final result = await showDialog<List<Debt>>(
      context: context,
      builder: (_) => DebtDialog(isSplit: isSplit),
    );
    if (result == null) return;
    await _run(() => _repository.insertAll(result));
  }

  Future<void> _delete(Debt debt) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: const Text('Hapus catatan?'),
        content: Text(
          '${debt.friendName}, ${CurrencyFormatter.format(debt.amount)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(
              'Hapus',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _run(() => _repository.delete(debt.id!));
  }

  int _unpaid(List<Debt> debts, DebtDirection direction) => debts
      .where((d) => !d.isPaid && d.direction == direction)
      .fold(0, (total, d) => total + d.amount);

  Widget _tile(Debt debt) {
    final owedToMe = debt.direction == DebtDirection.owedToMe;
    final details = [
      owedToMe ? 'Utang ke kamu' : 'Utangmu',
      DateFormatter.pendek(debt.date),
      ?debt.note,
      if (debt.isPaid) 'Lunas ${DateFormatter.pendek(debt.paidAt!)}',
    ].join(' · ');

    final tile = ListTile(
      contentPadding: const EdgeInsets.only(left: 12, right: 4),
      leading: EmojiTile(
        debt.friendName.isEmpty
            ? '👤'
            : debt.friendName.characters.first.toUpperCase(),
        color: owedToMe ? AppColors.softMint : AppColors.softPink,
      ),
      title: Text(
        '${debt.friendName} · ${CurrencyFormatter.format(debt.amount)}',
        style: TextStyle(
          color: debt.isPaid
              ? AppColors.textSecondary
              : owedToMe
                  ? AppColors.success
                  : AppColors.danger,
          decoration: debt.isPaid ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Text(details),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Dicentang berarti sudah lunas.
          Checkbox(
            value: debt.isPaid,
            onChanged: (value) => _run(
              () => _repository.setPaid(
                debt.id!,
                value == true ? DateTime.now() : null,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Hapus catatan',
            onPressed: () => _delete(debt),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: tile,
    );
  }

  Widget _summary(String label, int amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              CurrencyFormatter.format(amount),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final debts = _debts;

    return Scaffold(
      appBar: AppBar(title: const Text('Patungan dan utang')),
      body: _failed
          ? ErrorState(onRetry: _retry)
          : debts == null
          ? const Center(child: CircularProgressIndicator())
          : debts.isEmpty
              ? const EmptyState(
                  icon: Icons.handshake_outlined,
                  emoji: '🤝',
                  title: 'Belum ada catatan',
                  message: 'Catat utang atau bagi tagihan patungan di sini.',
                )
              : ListView(
                  padding: const EdgeInsets.all(8),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _summary(
                            'Belum dibayar ke kamu',
                            _unpaid(debts, DebtDirection.owedToMe),
                            AppColors.softMint,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _summary(
                            'Belum kamu bayar',
                            _unpaid(debts, DebtDirection.iOwe),
                            AppColors.softPink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final debt in debts) _tile(debt),
                  ],
                ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _add(isSplit: false),
                  child: const Text('Catat utang'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => _add(isSplit: true),
                  child: const Text('Patungan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
