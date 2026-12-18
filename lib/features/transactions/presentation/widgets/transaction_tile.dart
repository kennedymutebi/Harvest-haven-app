import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/widgets/amount_text.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';
import 'package:intl/intl.dart';

/// Single transaction row matching Figma `Transaction Report (2).png`.
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.entry});

  final TransactionEntry entry;

  String? _buildMetaLine() {
    final parts = <String>[];
    if (entry.date != null) {
      parts.add(DateFormat('dd MMM yyyy').format(entry.date!));
    }
    if (entry.subtitle != null && entry.subtitle!.isNotEmpty) {
      parts.add(entry.subtitle!);
    }
    if (parts.isEmpty) return null;
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final isWithdrawal = entry.type == TransactionType.withdrawal;
    final metaLine = _buildMetaLine();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppDimens.s12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isWithdrawal ? AppColors.badge : null,
                  gradient: isWithdrawal ? null : AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isWithdrawal
                      ? Icons.water_drop_rounded
                      : Icons.receipt_long_rounded,
                  color: AppColors.onPrimary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppDimens.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.paragraphLargeBold
                          .copyWith(color: AppColors.textHeading),
                    ),
                    if (metaLine != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        metaLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.paragraphSmall
                            .copyWith(color: AppColors.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppDimens.s12),
              AmountText(
                entry.amount,
                tone: isWithdrawal ? AmountTone.negative : AmountTone.positive,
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
