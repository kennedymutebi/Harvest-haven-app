import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/widgets/amount_text.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';

/// Single ledger row showing formatted date on the left and UGX amount on the
/// right, separated by a hairline divider (matching `Group 12353.png` and
/// `Interest Rate.png`).
class SavingsRow extends StatelessWidget {
  const SavingsRow({
    super.key,
    required this.entry,
    required this.tone,
  });

  final SavingEntry entry;
  final AmountTone tone;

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

  /// Formats e.g. `DateTime(2026, 10, 4)` -> `"4th/ Oct/ 2026"`.
  static String formatDate(DateTime date) {
    final day = date.day;
    final suffix = (day >= 11 && day <= 13)
        ? 'th'
        : switch (day % 10) {
            1 => 'st',
            2 => 'nd',
            3 => 'rd',
            _ => 'th',
          };
    final month = _months[date.month - 1];
    return '$day$suffix/ $month/ ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppDimens.s16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  formatDate(entry.date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.paragraphMedium.copyWith(
                    color: AppColors.textHeading,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: AppDimens.s12),
              AmountText(
                entry.amount,
                tone: tone,
                showCurrency: true,
                style: AppText.paragraphMediumBold,
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }
}
