import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/currency_formatter.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';

/// Metallic-green gradient vertical bar chart using `fl_chart`, matching the
/// "Monthly Savings" card in Figma (`Transaction Report#2.png`).
class MonthlySavingsChart extends StatelessWidget {
  const MonthlySavingsChart({
    super.key,
    required this.points,
    this.height = 220,
  });

  final List<MonthlySavingPoint> points;
  final double height;

  double _computeMaxY() {
    if (points.isEmpty) return 600;
    final rawMax = points.map((p) => p.amount).reduce(math.max).toDouble();
    if (rawMax <= 600) return 600;
    final step = math.pow(10, (math.log(rawMax) / math.ln10).floor()).toDouble();
    return ((rawMax / step).ceil() * step).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text('No monthly savings data', style: AppText.paragraphSmall),
        ),
      );
    }

    final maxY = _computeMaxY();
    final interval = maxY / 6;

    return LayoutBuilder(
      builder: (context, constraints) {
        final rodWidth =
            ((constraints.maxWidth - 48) / (points.length * 2.4)).clamp(12.0, 22.0);

        return SizedBox(
          width: double.infinity,
          height: height,
          child: BarChart(
            BarChartData(
              minY: 0,
              maxY: maxY,
              alignment: BarChartAlignment.spaceAround,
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => AppColors.primaryDeep,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final label = points[group.x].month;
                    return BarTooltipItem(
                      '$label\n${Money.ugx(rod.toY.round())}',
                      AppText.paragraphSmallBold
                          .copyWith(color: AppColors.onPrimary),
                    );
                  },
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: interval,
                getDrawingHorizontalLine: (_) => const FlLine(
                  color: Color(0xFFD5E9DE),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: const Border(
                  bottom: BorderSide(color: Color(0xFF7D85E6), width: 1.5),
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    interval: interval,
                    getTitlesWidget: (value, meta) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Text(
                        value.round().toString(),
                        textAlign: TextAlign.right,
                        style: AppText.paragraphSmall
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final idx = value.round();
                      if (idx < 0 || idx >= points.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          points[idx].month,
                          style: AppText.paragraphSmall
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < points.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: points[i].amount.toDouble(),
                        width: rodWidth,
                        gradient: AppColors.primaryGradient,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(2),
                        ),
                        borderSide: const BorderSide(
                          color: Color(0x667D85E6),
                          width: 1,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
