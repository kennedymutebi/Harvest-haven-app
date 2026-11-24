import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/currency_formatter.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/core/widgets/metric_card.dart';
import 'package:harvest_haven_mobile/core/widgets/status_chip.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/dashboard_summary.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.summary,
    required this.onViewReport,
  });

  final DashboardSummary summary;
  final VoidCallback onViewReport;

  /// 48.7 -> "+48.70%", -3.2 -> "-3.20%"
  static String formatChange(double percent) =>
      '${percent >= 0 ? '+' : ''}${percent.toStringAsFixed(2)}%';

  @override
  Widget build(BuildContext context) {
    final positive = summary.changePercent >= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Total Balance', style: AppText.paragraphMedium),
            const Spacer(),
            AppTextLink('View report', onPressed: onViewReport),
          ],
        ),
        const SizedBox(height: AppDimens.s8),
        Row(
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  Money.ugx(summary.totalBalance),
                  style: AppText.h1.copyWith(fontSize: 28),
                ),
              ),
            ),
            const SizedBox(width: AppDimens.s8),
            StatusChip(
              formatChange(summary.changePercent),
              background: positive ? AppColors.primaryDeep : AppColors.danger,
            ),
          ],
        ),
        const SizedBox(height: AppDimens.s16),
        Row(
          children: [
            Expanded(
                child: MetricCard(
                    label: 'Withdrawals', amount: summary.withdrawals)),
            const SizedBox(width: AppDimens.s8),
            Expanded(
                child: MetricCard(label: 'Charges', amount: summary.charges)),
            const SizedBox(width: AppDimens.s8),
            Expanded(
                child: MetricCard(label: 'Deposits', amount: summary.deposits)),
          ],
        ),
        const SizedBox(height: AppDimens.s8),
        Row(
          children: [
            Expanded(
                child:
                    MetricCard(label: 'Last month', amount: summary.lastMonth)),
            const SizedBox(width: AppDimens.s8),
            Expanded(
                child:
                    MetricCard(label: 'This month', amount: summary.thisMonth)),
          ],
        ),
      ],
    );
  }
}