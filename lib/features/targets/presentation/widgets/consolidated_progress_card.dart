import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/currency_formatter.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/core/widgets/progress_ring.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';

/// Hero summary card at the top of `TargetsPage` matching Figma
/// `Transaction Report (1).png`.
class ConsolidatedProgressCard extends StatelessWidget {
  const ConsolidatedProgressCard({
    super.key,
    required this.overview,
    required this.onNewTarget,
  });

  final TargetsOverview overview;
  final VoidCallback onNewTarget;

  @override
  Widget build(BuildContext context) {
    final percent = overview.totalProgressPercent;
    final remaining = overview.totalRemaining;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.summaryPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radius),
        gradient: const RadialGradient(
          center: Alignment(0.95, -0.85),
          radius: 1.1,
          colors: [Color(0xFFD9F0E3), Color(0xFFFFFFFF)],
          stops: [0.0, 0.72],
        ),
        boxShadow: AppDimens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.s12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDeep,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.trending_up_rounded,
                            size: 14,
                            color: AppColors.onPrimary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '$percent% Total Progress',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.paragraphSmallBold
                                  .copyWith(color: AppColors.onPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimens.s12),
                    Text(
                      'Consolidated Savings Horizon',
                      style: AppText.paragraphSmall
                          .copyWith(color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimens.s12),
              ProgressRing(
                value: overview.totalProgress,
                size: 68,
                strokeWidth: 7,
                trackColor: const Color(0xFFE7EEF0),
                child: Text(
                  '$percent%',
                  style: AppText.paragraphSmallBold
                      .copyWith(color: AppColors.textHeading),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.s12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: Money.ugx(overview.totalSaved),
                    style: AppText.display.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: '  /  ${Money.ugx(overview.totalTarget)}',
                    style: AppText.paragraphLarge
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppDimens.s8),
          Text.rich(
            TextSpan(
              style: AppText.paragraphSmall
                  .copyWith(color: AppColors.textSecondary),
              children: remaining > 0
                  ? [
                      const TextSpan(text: 'You are only '),
                      TextSpan(
                        text: Money.ugx(remaining),
                        style: AppText.paragraphSmallBold
                            .copyWith(color: AppColors.textHeading),
                      ),
                      const TextSpan(
                        text: ' away from funding all current milestones!',
                      ),
                    ]
                  : const [
                      TextSpan(
                        text: 'All current savings milestones are funded!',
                      ),
                    ],
            ),
          ),
          const SizedBox(height: AppDimens.s20),
          AppButton(
            label: 'New Savings Target',
            icon: Icons.add_circle_outline_rounded,
            onPressed: onNewTarget,
          ),
        ],
      ),
    );
  }
}
