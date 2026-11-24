import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/currency_formatter.dart';

/// Coloured card: "Money received" (green) or "Money withdrawn" (red).
class MoneyActivityCard extends StatelessWidget {
  const MoneyActivityCard({
    super.key,
    required this.label,
    required this.amount,
    required this.icon,
    required this.background,
  });

  final String label;
  final num amount;
  final IconData icon;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.cardPadding),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppDimens.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
                color: Color(0x33FFFFFF), shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: Colors.white),
          ),
          const SizedBox(height: AppDimens.s12),
          Text(label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.paragraphSmall.copyWith(color: Colors.white)),
          const SizedBox(height: AppDimens.s4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(Money.number(amount),
                style: AppText.h3.copyWith(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}