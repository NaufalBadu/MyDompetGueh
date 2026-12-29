import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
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

  /// "#62D99B" menjadi Color.
  Color _color(CategoryModel? category) {
    final hex = category?.color.replaceFirst('#', '') ?? '';
    final value = int.tryParse(hex, radix: 16);
    return value == null ? AppColors.textSecondary : Color(0xFF000000 | value);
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
                    color: _color(_category(item.categoryId)),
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
                  color: _color(_category(item.categoryId)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_category(item.categoryId)?.name ?? 'Lainnya'),
                ),
                const SizedBox(width: 8),
                Text(
                  percentLabel(item.amount, total),
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(width: 12),
                Text(
                  CurrencyFormatter.format(item.amount),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
