import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/hex_color.dart';
import '../../transactions/models/category_model.dart';
import '../services/category_stats.dart';

/// Grafik donat pengeluaran per kategori beserta rinciannya.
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
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 56,
              sectionsSpace: 2,
              sections: [
                for (final item in totals)
                  PieChartSectionData(
                    value: item.amount.toDouble(),
                    color: hexColor(_category(item.categoryId)?.color),
                    radius: 36,
                    showTitle: false,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final item in totals)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 12,
                  color: hexColor(_category(item.categoryId)?.color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      Text(_category(item.categoryId)?.name ?? 'Lainnya'),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${percentLabel(item.amount, total)}  ',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            TextSpan(
                              text: CurrencyFormatter.format(item.amount),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
