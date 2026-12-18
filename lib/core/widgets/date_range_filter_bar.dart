import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:intl/intl.dart';

/// Compact date-range filter bar showing "This month" by default and letting
/// the member pick an explicit date range (with a one-tap reset back to the
/// current month).
class DateRangeFilterBar extends StatelessWidget {
  const DateRangeFilterBar({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.onRangePicked,
    required this.onReset,
  });

  final DateTime? fromDate;
  final DateTime? toDate;
  final ValueChanged<DateTimeRange> onRangePicked;
  final VoidCallback onReset;

  bool get _hasCustomRange => fromDate != null || toDate != null;

  String _rangeLabel() {
    if (!_hasCustomRange) {
      return 'This month (${DateFormat('MMM yyyy').format(DateTime.now())})';
    }
    final fmt = DateFormat('dd MMM yyyy');
    final start = fromDate != null ? fmt.format(fromDate!) : 'Start';
    final end = toDate != null ? fmt.format(toDate!) : 'Today';
    return '$start – $end';
  }

  Future<void> _pickRange(BuildContext context) async {
    final now = DateTime.now();
    final initialStart = fromDate ?? DateTime(now.year, now.month, 1);
    final initialEnd = toDate ?? now;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: DateTimeRange(
        start: initialStart.isAfter(initialEnd) ? initialEnd : initialStart,
        end: initialEnd,
      ),
    );
    if (picked != null) {
      onRangePicked(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppDimens.s8,
      runSpacing: AppDimens.s8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          key: const Key('date_range_label'),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 14,
                color: AppColors.primaryDeep,
              ),
              const SizedBox(width: 6),
              Text(
                _rangeLabel(),
                style: AppText.paragraphSmallBold
                    .copyWith(color: AppColors.primaryDeep),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          key: const Key('pick_date_range_button'),
          onPressed: () => _pickRange(context),
          icon: const Icon(Icons.date_range_rounded, size: 16),
          label: const Text('Filter dates'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primaryDeep,
            side: const BorderSide(color: AppColors.border),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          ),
        ),
        if (_hasCustomRange)
          TextButton(
            key: const Key('reset_date_range_button'),
            onPressed: onReset,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textMuted,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            ),
            child: const Text('This month'),
          ),
      ],
    );
  }
}
