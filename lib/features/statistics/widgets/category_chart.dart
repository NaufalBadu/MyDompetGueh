import 'package:flutter/material.dart';

import '../../../core/utils/category_emoji.dart';
import '../../../core/widgets/emoji_tile.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/hex_color.dart';
import '../../transactions/models/category_model.dart';
import '../services/category_stats.dart';

/// Batang pengeluaran per kategori beserta rinciannya.
class CategoryChart extends StatelessWidget {
  const CategoryChart({
    super.key,
    required this.totals,
    required this.categories,
  });

  /// Tidak boleh kosong.
  final List<CategoryTotal> totals;
  final List<CategoryModel> categories;

  CategoryModel? _category(int id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final total = totals.fold(0, (sum, item) => sum + item.amount);

    return Column(
      children: [
        for (final item in totals)
          _row(
            _category(item.categoryId)?.name ?? 'Lainnya',
            hexColor(_category(item.categoryId)?.color),
            item.amount,
            total,
          ),
      ],
    );
  }

  Widget _row(String name, Color color, int amount, int total) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          EmojiTile(
            categoryEmoji(name),
            color: color.withValues(alpha: 0.18),
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    Text(name),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${percentLabel(amount, total)}  ',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          TextSpan(
                            text: CurrencyFormatter.format(amount),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: total == 0 ? 0 : amount / total,
                  color: color,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
