import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';

/// Horizontal scrollable category chips (`Emergency`, `Education`,
/// `Bills & Debt`, `General`) matching Figma `Transaction Report.png`.
class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final TargetCategory selected;
  final ValueChanged<TargetCategory> onChanged;

  static const _items = [
    (TargetCategory.emergency, 'Emergency', Icons.shield_outlined),
    (TargetCategory.education, 'Education', Icons.school_outlined),
    (TargetCategory.billsAndDebt, 'Bills & Debt', Icons.receipt_long_outlined),
    (TargetCategory.general, 'General', Icons.flag_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < _items.length; i++) ...[
            if (i > 0) const SizedBox(width: AppDimens.s8),
            _CategoryChip(
              label: _items[i].$2,
              icon: _items[i].$3,
              selected: selected == _items[i].$1,
              onTap: () => onChanged(_items[i].$1),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.primaryGradient : null,
          color: selected ? null : const Color(0xFFF0F1F5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? AppColors.onPrimary : AppColors.primaryDeep,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppText.paragraphSmallBold.copyWith(
                color: selected ? AppColors.onPrimary : AppColors.textHeading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
