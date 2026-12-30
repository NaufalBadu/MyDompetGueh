import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../services/daily_stats.dart';

/// Grafik batang pengeluaran harian. Sentuh batang untuk melihat nominalnya.
class DailyChart extends StatelessWidget {
  const DailyChart({super.key, required this.days});

  /// Tidak boleh kosong, dan minimal satu hari nominalnya di atas nol.
  final List<DailyTotal> days;

  @override
  Widget build(BuildContext context) {
    final highest =
        days.fold(0, (max, d) => d.amount > max ? d.amount : max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tertinggi ${CurrencyFormatter.format(highest)}',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: highest * 1.1,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                topTitles: const AxisTitles(),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: MediaQuery.textScalerOf(context).scale(28),
                    getTitlesWidget: (value, meta) {
                      final date = days[value.toInt()].date;
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          '${date.day}/${date.month}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipColor: (_) => AppColors.background,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final day = days[group.x];
                    return BarTooltipItem(
                      '${DateFormatter.pendek(day.date)}\n'
                      '${CurrencyFormatter.format(day.amount)}',
                      const TextStyle(color: AppColors.textPrimary),
                    );
                  },
                ),
              ),
              barGroups: [
                for (var i = 0; i < days.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: days[i].amount.toDouble(),
                        color: AppColors.primary,
                        width: 18,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
