import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/currency_formatter.dart';
import 'package:harvest_haven_mobile/core/widgets/app_card.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';

/// Period summary card matching Figma `Payemt Jhistory.png`.
/// Supports expanding/collapsing on tap so collapsed months (like July in
/// Figma) can be inspected interactively.
class MonthSummaryCard extends StatefulWidget {
  const MonthSummaryCard({super.key, required this.summary});

  final MonthSummary summary;

  @override
  State<MonthSummaryCard> createState() => _MonthSummaryCardState();
}

class _MonthSummaryCardState extends State<MonthSummaryCard> {
  late bool _expanded = widget.summary.initiallyExpanded;

  @override
  void didUpdateWidget(covariant MonthSummaryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.summary.id != widget.summary.id) {
      _expanded = widget.summary.initiallyExpanded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;

    return AppCard(
      padding: const EdgeInsets.all(AppDimens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            key: Key('history_card_header_${s.id}'),
            borderRadius: BorderRadius.circular(18),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.s12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: AppColors.onPrimary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        s.periodLabel,
                        style: AppText.paragraphSmallBold
                            .copyWith(color: AppColors.onPrimary),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (_expanded && s.asOfDate != null) ...[
                  const Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: AppDimens.s4),
                  Text(
                    s.asOfDate!,
                    style: AppText.paragraphSmall
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
          if (_expanded) ...[
            const SizedBox(height: AppDimens.s16),
            Row(
              children: [
                Expanded(
                  child: _SummaryMetricBox(
                    icon: Icons.south_west_rounded,
                    label: 'Total collected',
                    amount: s.totalCollected,
                  ),
                ),
                const SizedBox(width: AppDimens.s12),
                Expanded(
                  child: _SummaryMetricBox(
                    icon: Icons.north_east_rounded,
                    label: 'Total withdrawn',
                    amount: s.totalWithdrawn,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.s12),
            _DetailAmountRow(
              icon: Icons.receipt_outlined,
              label: 'Charges',
              amount: s.charges,
            ),
            const SizedBox(height: AppDimens.s8),
            _DetailAmountRow(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Closing balance',
              amount: s.closingBalance,
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryMetricBox extends StatelessWidget {
  const _SummaryMetricBox({
    required this.icon,
    required this.label,
    required this.amount,
  });

  final IconData icon;
  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.s12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.cardBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: AppDimens.s4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.paragraphSmall
                      .copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.s8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              Money.ugx(amount),
              style: AppText.h3.copyWith(
                color: AppColors.primaryDeep,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailAmountRow extends StatelessWidget {
  const _DetailAmountRow({
    required this.icon,
    required this.label,
    required this.amount,
  });

  final IconData icon;
  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textMuted),
        const SizedBox(width: AppDimens.s8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                AppText.paragraphSmall.copyWith(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: AppDimens.s8),
        Text(
          Money.ugx(amount),
          style: AppText.paragraphSmallBold.copyWith(color: AppColors.link),
        ),
      ],
    );
  }
}
