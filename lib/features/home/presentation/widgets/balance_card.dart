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
    this.onViewAnalytics,
  });

  final DashboardSummary summary;
  final VoidCallback onViewReport;
  final VoidCallback? onViewAnalytics;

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
            Expanded(
              child: Text(
                'Total Balance',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.paragraphLarge
                    .copyWith(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(width: AppDimens.s8),
            AppTextLink(
              'View report',
              onPressed: onViewReport,
              style: AppText.paragraphMediumBold
                  .copyWith(color: AppColors.primaryDeep),
            ),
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
                  style: AppText.h1.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppDimens.s12),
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
                label: 'Withdrawals',
                amount: summary.withdrawals,
              ),
            ),
            const SizedBox(width: AppDimens.s8),
            Expanded(
              child: MetricCard(label: 'Charges', amount: summary.charges),
            ),
            const SizedBox(width: AppDimens.s8),
            Expanded(
              child: MetricCard(label: 'Deposits', amount: summary.deposits),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.s12),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                key: const Key('metric_last_month'),
                label: 'Last month',
                amount: summary.lastMonth,
                showChevron: true,
                onTap: onViewAnalytics,
              ),
            ),
            const SizedBox(width: AppDimens.s12),
            Expanded(
              child: MetricCard(
                key: const Key('metric_this_month'),
                label: 'This month',
                amount: summary.thisMonth,
                showChevron: true,
                onTap: onViewAnalytics,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
