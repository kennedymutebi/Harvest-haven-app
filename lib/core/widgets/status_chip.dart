import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';

/// Small pill: "+48.70%", "Today", "TOP GOAL".
class StatusChip extends StatelessWidget {
  const StatusChip(
    this.label, {
    super.key,
    this.background = AppColors.primaryDeep,
    this.foreground = Colors.white,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.s8, vertical: AppDimens.s4 / 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label,
          maxLines: 1,
          style: AppText.paragraphSmallBold.copyWith(color: foreground)),
    );
  }
}