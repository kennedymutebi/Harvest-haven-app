import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';

/// "View savings" and "View withdrawals" shortcuts at the bottom of Home.
class ViewButtonsRow extends StatelessWidget {
  const ViewButtonsRow({
    super.key,
    required this.onViewSavings,
    required this.onViewWithdrawals,
  });

  final VoidCallback onViewSavings;
  final VoidCallback onViewWithdrawals;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PillButton(
            label: 'View savings',
            background: AppColors.inactive,
            foreground: AppColors.textHeading,
            onTap: onViewSavings,
          ),
        ),
        const SizedBox(width: AppDimens.s12),
        Expanded(
          child: _PillButton(
            label: 'View withdrawals',
            background: const Color(0x1AEE2737), // danger at 10%
            foreground: AppColors.danger,
            onTap: onViewWithdrawals,
          ),
        ),
      ],
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimens.radius);
    return SizedBox(
      height: AppDimens.controlHeight,
      child: Material(
        color: background,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.s8),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.paragraphMediumBold.copyWith(color: foreground),
              ),
            ),
          ),
        ),
      ),
    );
  }
}