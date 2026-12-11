import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/widgets/status_chip.dart';

/// Priority Allocation row with `TOP GOAL` badge and green switch matching
/// Figma `Transaction Report.png`.
class PrioritySwitch extends StatelessWidget {
  const PrioritySwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppDimens.s8,
                runSpacing: AppDimens.s4,
                children: [
                  Text(
                    'Priority Allocation',
                    style: AppText.h3.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const StatusChip(
                    'TOP GOAL',
                    background: Color(0xFFDCE4FF),
                    foreground: AppColors.textHeading,
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.s4),
              Text(
                'Fund this milestone first before other secondary targets.',
                style: AppText.paragraphSmall
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppDimens.s8),
        Switch(
          key: const Key('priority_allocation_switch'),
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: AppColors.primaryDeep,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
