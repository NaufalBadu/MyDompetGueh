import 'package:flutter/material.dart';

import '../../../core/widgets/emoji_tile.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_card.dart';
import '../models/savings_goal.dart';

/// Satu target beserta progresnya.
class GoalCard extends StatelessWidget {
  const GoalCard({
    super.key,
    required this.goal,
    required this.onSave,
    required this.onTake,
    required this.onEdit,
    required this.onDelete,
  });

  final SavingsGoal goal;
  final VoidCallback onSave;
  final VoidCallback onTake;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: AppColors.textSecondary);
    final date = goal.targetDate;
    final daily = goal.dailyNeeded(DateTime.now());

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              EmojiTile(
                goal.isReached ? '🎉' : '🎯',
                color: goal.isReached ? AppColors.softMint : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  goal.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Ubah target',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Hapus target',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          Text(
            '${CurrencyFormatter.format(goal.savedAmount)} dari '
            '${CurrencyFormatter.format(goal.targetAmount)}',
          ),
          const SizedBox(height: 8),
          // Batang bergerak halus setiap kali menabung atau mengambil.
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: goal.progress),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            builder: (_, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 10,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            goal.isReached
                ? 'Tercapai!'
                : '${goal.percent}%, kurang '
                    '${CurrencyFormatter.format(goal.remaining)}',
            style: goal.isReached
                ? TextStyle(color: AppColors.success)
                : muted,
          ),
          if (date != null)
            Text('Target ${DateFormatter.panjang(date)}', style: muted),
          if (daily != null)
            Text(
              'Sisihkan ${CurrencyFormatter.format(daily)} per hari',
              style: muted,
            ),
          if (date != null && daily == null && !goal.isReached)
            Text(
              'Tanggal target sudah lewat.',
              style: TextStyle(color: AppColors.warning),
            ),
          const SizedBox(height: 8),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: 8,
            children: [
              TextButton(
                onPressed: goal.savedAmount > 0 ? onTake : null,
                child: const Text('Ambil'),
              ),
              FilledButton.tonal(
                // Tema membuat tombol selebar layar, di sini tidak perlu.
                style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
                onPressed: onSave,
                child: const Text('Nabung'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
