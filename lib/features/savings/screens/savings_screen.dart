import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../models/savings_goal.dart';
import '../repositories/savings_repository.dart';
import '../widgets/amount_dialog.dart';
import '../widgets/goal_card.dart';
import '../widgets/goal_dialog.dart';

/// Daftar target tabungan. Terpisah dari saldo dan dana aman.
class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key, this.repository});

  /// Hanya diisi saat testing.
  final SavingsRepository? repository;

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  late final _repository =
      widget.repository ?? SavingsRepository(DatabaseHelper.instance);

  /// Null selama memuat.
  List<SavingsGoal>? _goals;

  @override
  void initState() {
    super.initState();
    _load();
  }

  bool _failed = false;

  Future<void> _load() async {
    try {
      final goals = await _repository.getAll();
      if (!mounted) return;
      setState(() {
        _goals = goals;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _retry() {
    setState(() {
      _goals = null;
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

  Future<void> _openForm([SavingsGoal? goal]) async {
    final result = await showDialog<SavingsGoal>(
      context: context,
      builder: (_) => GoalDialog(goal: goal),
    );
    if (result == null) return;
    await _run(
      () => goal == null
          ? _repository.insert(result)
          : _repository.update(result),
    );
  }

  Future<void> _move(SavingsGoal goal, {required bool take}) async {
    final amount = await showDialog<int>(
      context: context,
      builder: (_) => AmountDialog(
        title: take ? 'Ambil tabungan' : 'Nabung',
        max: take ? goal.savedAmount : null,
      ),
    );
    if (amount == null) return;
    await _run(() => _repository.addSaved(goal.id!, take ? -amount : amount));
  }

  Future<void> _delete(SavingsGoal goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: const Text('Hapus target?'),
        content: Text('"${goal.name}" beserta progresnya akan dihapus.'),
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
    await _run(() => _repository.delete(goal.id!));
  }

  @override
  Widget build(BuildContext context) {
    final goals = _goals;

    return Scaffold(
      appBar: AppBar(title: const Text('Target tabungan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Target'),
      ),
      body: _failed
          ? ErrorState(onRetry: _retry)
          : goals == null
          ? const Center(child: CircularProgressIndicator())
          : goals.isEmpty
              ? const EmptyState(
                  icon: Icons.savings_outlined,
                  emoji: '🐷',
                  title: 'Belum ada target',
                  message: 'Buat target, lalu catat setiap kali menabung.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  // Baris pertama adalah total terkumpul.
                  itemCount: goals.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return HeroCard(
                        child: HeroAmount(
                          label: 'Total terkumpul',
                          value: CurrencyFormatter.format(
                            goals.fold(0, (total, g) => total + g.savedAmount),
                          ),
                        ),
                      );
                    }
                    final goal = goals[index - 1];
                    return GoalCard(
                      goal: goal,
                      onSave: () => _move(goal, take: false),
                      onTake: () => _move(goal, take: true),
                      onEdit: () => _openForm(goal),
                      onDelete: () => _delete(goal),
                    );
                  },
                ),
    );
  }
}
