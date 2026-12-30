import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_card.dart';
import '../../transactions/services/category_limit.dart';

/// Peringatan kategori yang mendekati atau melewati batas.
class LimitCard extends StatelessWidget {
  const LimitCard({super.key, required this.limits});

  /// Hanya yang perlu diperingatkan, tidak boleh kosong.
  final List<CategoryLimit> limits;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Batas kategori', style: Theme.of(context).textTheme.titleMedium),
          for (final limit in limits) ...[
            const SizedBox(height: 12),
            Text(
              limit.message,
              style: TextStyle(
                color: limit.isOver ? AppColors.danger : AppColors.warning,
              ),
            ),
            const SizedBox(height: 6),
            // Batang terisi pelan-pelan.
            TweenAnimationBuilder<double>(
              tween: Tween(
                begin: 0,
                end: limit.isOver ? 1 : limit.spent / limit.limit,
              ),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOut,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                color: limit.isOver ? AppColors.danger : AppColors.warning,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
