import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/currency_formatter.dart';

enum AmountTone { neutral, positive, negative }

/// Shows money everywhere in the app: 500000 -> "500,000".
/// positive = green (savings), negative = red (withdrawals).
class AmountText extends StatelessWidget {
  const AmountText(
    this.amount, {
    super.key,
    this.tone = AmountTone.neutral,
    this.style,
    this.showCurrency = false,
  });

  final num amount;
  final AmountTone tone;
  final TextStyle? style;
  final bool showCurrency;

  @override
  Widget build(BuildContext context) {
    final color = switch (tone) {
      AmountTone.neutral => AppColors.textHeading,
      AmountTone.positive => AppColors.success,
      AmountTone.negative => AppColors.danger,
    };
    return Text(
      showCurrency ? Money.ugx(amount) : Money.number(amount),
      style: (style ?? AppText.paragraphLargeBold).copyWith(color: color),
    );
  }
}