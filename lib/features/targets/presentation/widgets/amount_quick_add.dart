import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/currency_formatter.dart';

/// Quick-add UGX increment pills (`+500`, `+1,000`, `+2,500`, `+5,000`)
/// matching Figma `Transaction Report.png`.
class AmountQuickAdd extends StatelessWidget {
  const AmountQuickAdd({
    super.key,
    required this.onAdd,
    this.highlightedAmount,
    this.increments = const [500, 1000, 2500, 5000],
  });

  final ValueChanged<int> onAdd;
  final int? highlightedAmount;
  final List<int> increments;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppDimens.s8,
      runSpacing: AppDimens.s8,
      alignment: WrapAlignment.center,
      children: [
        for (final amount in increments)
          _QuickAddPill(
            label: '+${Money.number(amount)}',
            highlighted: highlightedAmount == amount,
            onTap: () => onAdd(amount),
          ),
      ],
    );
  }
}

class _QuickAddPill extends StatelessWidget {
  const _QuickAddPill({
    required this.label,
    required this.highlighted,
    required this.onTap,
  });

  final String label;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF0F1F5),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: highlighted ? 14 : 12,
            vertical: highlighted ? 8 : 6,
          ),
          child: Text(
            label,
            style: highlighted
                ? AppText.paragraphMediumBold
                    .copyWith(color: AppColors.textHeading)
                : AppText.paragraphSmall
                    .copyWith(color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}
