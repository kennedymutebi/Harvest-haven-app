import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/widgets/app_tab_bar.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';

/// 3-segment Daily / Monthly / Annual pill tab bar matching `Payemt Jhistory.png`.
class HistoryTabBar extends StatelessWidget {
  const HistoryTabBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final HistoryPeriod selected;
  final ValueChanged<HistoryPeriod> onChanged;

  static const _periods = [
    HistoryPeriod.daily,
    HistoryPeriod.monthly,
    HistoryPeriod.annual,
  ];

  static const _labels = ['Daily', 'Monthly', 'Annual'];

  @override
  Widget build(BuildContext context) {
    return AppTabBar(
      labels: _labels,
      selectedIndex: _periods.indexOf(selected),
      onChanged: (index) => onChanged(_periods[index]),
    );
  }
}
