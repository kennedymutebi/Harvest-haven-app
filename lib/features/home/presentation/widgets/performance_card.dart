import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/widgets/progress_ring.dart';

/// Green gradient card with the thick progress ring and caption.
class PerformanceCard extends StatelessWidget {
  const PerformanceCard({
    super.key,
    required this.progress,
    required this.targetName,
  });

  final double progress; // 0.0 to 1.0
  final String targetName;

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(AppDimens.cardPadding),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ProgressRing(
            value: progress,
            size: 110,
            strokeWidth: 11,
            trackColor: const Color(0x2B060F27),
            child: Text(
              '$percent%',
              style: AppText.h1.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textHeading,
              ),
            ),
          ),
          const SizedBox(height: AppDimens.s16),
          Text(
            '$percent% collected for the $targetName target',
            textAlign: TextAlign.center,
            style: AppText.paragraphSmallBold
                .copyWith(color: AppColors.textHeading),
          ),
        ],
      ),
    );
  }
}
