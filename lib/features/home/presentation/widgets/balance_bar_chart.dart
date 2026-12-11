import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';

/// Bi-colored floating range bar chart matching the "Balance" card in Figma
/// (`Transaction Report#2.png`). Scales responsively to available width.
class BalanceBarChart extends StatelessWidget {
  const BalanceBarChart({
    super.key,
    required this.points,
    required this.selectedMonth,
    this.onMonthSelected,
    this.height = 176,
  });

  final List<MonthlyBalancePoint> points;
  final String selectedMonth;
  final ValueChanged<String>? onMonthSelected;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text('No balance data', style: AppText.paragraphSmall),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          height: height - 32,
          child: CustomPaint(
            painter: _BalanceRangePainter(points: points),
          ),
        ),
        const SizedBox(height: AppDimens.s12),
        Row(
          children: [
            for (final point in points)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onMonthSelected == null
                      ? null
                      : () => onMonthSelected!(point.month),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppDimens.s4),
                    child: Text(
                      point.month,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.paragraphSmallBold.copyWith(
                        color: point.month.toLowerCase() ==
                                selectedMonth.toLowerCase()
                            ? AppColors.primary
                            : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _BalanceRangePainter extends CustomPainter {
  _BalanceRangePainter({required this.points});

  final List<MonthlyBalancePoint> points;

  static const _topSegment = Color(0xFF52B788);
  static const _midSegment = Color(0xFFE3EFE8);
  static const _bottomSegment = Color(0xFF3B8E67);

  @override
  void paint(Canvas canvas, Size size) {
    final maxValue = points
        .map((p) => p.high)
        .fold<double>(100, (a, b) => a > b ? a : b);

    // 1. Subtle dashed horizontal gridlines
    final gridPaint = Paint()
      ..color = AppColors.gridline
      ..strokeWidth = 1;
    const gridRows = 5;
    for (var i = 1; i <= gridRows; i++) {
      final y = size.height * (i / (gridRows + 1));
      const dashW = 5.0;
      const gapW = 4.0;
      var x = 0.0;
      while (x < size.width) {
        final endX = (x + dashW).clamp(0.0, size.width);
        canvas.drawLine(Offset(x, y), Offset(endX, y), gridPaint);
        x += dashW + gapW;
      }
    }

    // 2. Floating bi-colored capsule bars
    final slotW = size.width / points.length;
    final barW = (slotW * 0.20).clamp(6.0, 10.0);
    final radius = Radius.circular(barW / 2);

    double yFor(double val) =>
        size.height - ((val.clamp(0, maxValue) / maxValue) * size.height);

    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      final cx = slotW * (i + 0.5);
      final left = cx - barW / 2;

      final topY = yFor(p.high);
      final bottomY = yFor(p.low);
      final midY = yFor(p.mid);
      final totalH = (bottomY - topY).abs();
      if (totalH < 4) continue;

      final gapHalf = (totalH * 0.14).clamp(4.0, 11.0);
      final upperEnd = (midY - gapHalf).clamp(topY + 2, bottomY - 2);
      final lowerStart = (midY + gapHalf).clamp(topY + 2, bottomY - 2);

      // Middle pale-sage connecting segment
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(left, topY, left + barW, bottomY),
          radius,
        ),
        Paint()..color = _midSegment,
      );

      // Upper mint-green segment
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(left, topY, left + barW, upperEnd),
          topLeft: radius,
          topRight: radius,
        ),
        Paint()..color = _topSegment,
      );

      // Lower deep-green segment
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(left, lowerStart, left + barW, bottomY),
          bottomLeft: radius,
          bottomRight: radius,
        ),
        Paint()..color = _bottomSegment,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BalanceRangePainter old) => old.points != points;
}
