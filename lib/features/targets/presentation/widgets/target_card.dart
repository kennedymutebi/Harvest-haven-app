import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/currency_formatter.dart';
import 'package:harvest_haven_mobile/core/widgets/app_card.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';

/// Savings milestone card matching Figma `Transaction Report (1).png`.
class TargetCard extends StatelessWidget {
  const TargetCard({
    super.key,
    required this.target,
    this.onMoreTap,
    this.onEditTap,
    this.onDeleteTap,
    this.now,
  });

  final SavingsTarget target;
  final VoidCallback? onMoreTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;
  final DateTime Function()? now;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  (Color bg, IconData icon) _categoryVisual(TargetCategory category) {
    return switch (category) {
      TargetCategory.education => (
          const Color(0xFFE4ECFF),
          Icons.school_rounded,
        ),
      TargetCategory.emergency => (
          const Color(0xFF9DF7D0),
          Icons.shield_rounded,
        ),
      TargetCategory.billsAndDebt => (
          const Color(0xFFFFEED6),
          Icons.receipt_long_rounded,
        ),
      TargetCategory.general => (
          AppColors.primaryLight,
          Icons.flag_rounded,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (badgeColor, icon) = _categoryVisual(target.category);
    final percent = target.progressPercent;
    final caption = target.statusCaption ?? 'reached';

    return AppCard(
      padding: const EdgeInsets.all(AppDimens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 24, color: AppColors.textHeading),
              ),
              const SizedBox(width: AppDimens.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      target.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.h3.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AppDimens.s4),
                    _buildMetaLine(),
                  ],
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                onPressed: onMoreTap,
                icon: const Icon(
                  Icons.more_vert_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.s16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    Money.ugx(target.savedAmount),
                    style: AppText.h1.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.s8),
              Text(
                'of ${Money.ugx(target.targetAmount)}',
                style: AppText.paragraphSmall
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.s12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Container(
              height: 8,
              width: double.infinity,
              color: const Color(0xFFECEEF2),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: target.progress,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppDimens.s12),
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 16,
                color: AppColors.primaryDeep,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$percent% $caption',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.paragraphSmall
                      .copyWith(color: AppColors.textPrimary),
                ),
              ),
              if (onEditTap != null)
                TextButton.icon(
                  key: Key('target_edit_${target.id}'),
                  onPressed: onEditTap,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryDeep,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: const Text('Edit'),
                ),
              if (onDeleteTap != null)
                TextButton.icon(
                  key: Key('target_delete_${target.id}'),
                  onPressed: onDeleteTap,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 15),
                  label: const Text('Delete'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaLine() {
    final due = target.targetDate;
    if (due == null) {
      return Row(
        children: [
          const Icon(
            Icons.all_inclusive_rounded,
            size: 14,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              'Open Horizon • Ongoing cushion',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.paragraphSmall
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      );
    }

    final today = (now ?? DateTime.now)();
    final daysLeft = due.difference(today).inDays;
    final dateText = '${_months[due.month - 1]} ${due.day}, ${due.year}';
    final countdown = daysLeft >= 0 ? '$daysLeft days left' : 'Past due';

    return Row(
      children: [
        const Icon(
          Icons.calendar_today_outlined,
          size: 13,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text.rich(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            TextSpan(
              style: AppText.paragraphSmall
                  .copyWith(color: AppColors.textSecondary),
              children: [
                TextSpan(text: 'Due $dateText • '),
                TextSpan(
                  text: countdown,
                  style: AppText.paragraphSmallBold.copyWith(
                    color: daysLeft >= 0
                        ? AppColors.primaryDeep
                        : AppColors.danger,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
