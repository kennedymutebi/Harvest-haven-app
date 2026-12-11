import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';

/// Divider-separated settings menu row matching Figma `Setting #1.png`.
/// Supports either a trailing chevron (for navigable rows) or a clean trailing
/// value string (for `Customer ID`, avoiding the Figma chevron overlap).
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.title,
    this.trailingValue,
    this.showChevron = true,
    this.onTap,
  });

  final String title;
  final String? trailingValue;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppDimens.s16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.paragraphLarge.copyWith(
                      color: AppColors.textHeading,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (trailingValue != null) ...[
                  const SizedBox(width: AppDimens.s12),
                  Text(
                    trailingValue!,
                    style: AppText.paragraphSmallBold
                        .copyWith(color: AppColors.textMuted),
                  ),
                ],
                if (showChevron) ...[
                  const SizedBox(width: AppDimens.s8),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: AppColors.placeholder,
                  ),
                ],
              ],
            ),
          ),
        ),
        const Divider(),
      ],
    );
  }
}
