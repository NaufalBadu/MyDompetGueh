import 'package:flutter/material.dart';

import '../../../core/widgets/emoji_tile.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/category_emoji.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/pill_button.dart';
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              EmojiTile(
                goal.isReached ? '🎉' : goalEmoji(goal.name),
                color: goal.isReached
                    ? AppColors.softMint
                    : AppColors.softPeach,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  goal.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              PopupMenuButton<VoidCallback>(
                tooltip: 'Ubah atau hapus target',
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  PopupMenuItem(value: onEdit, child: const Text('Ubah')),
                  PopupMenuItem(value: onDelete, child: const Text('Hapus')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${CurrencyFormatter.format(goal.savedAmount)} dari '
            '${CurrencyFormatter.format(goal.targetAmount)}',
            style: muted,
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
              color: goal.percent >= 50 ? AppColors.success : null,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            goal.isReached
                ? 'Tercapai!'
                : daily != null
                    ? '${goal.percent}%, sisihkan '
                        '${CurrencyFormatter.format(daily)} per hari'
                    : '${goal.percent}%, kurang '
                        '${CurrencyFormatter.format(goal.remaining)}',
            style: goal.isReached
                ? TextStyle(color: AppColors.success)
                : muted,
          ),
          if (date != null)
            Text('Target ${DateFormatter.panjang(date)}', style: muted),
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
              PillButton(
                label: 'Ambil',
                filled: false,
                onPressed: goal.savedAmount > 0 ? onTake : null,
              ),
              PillButton(label: 'Nabung', onPressed: onSave),
            ],
          ),
        ],
      ),
    );
  }
}
