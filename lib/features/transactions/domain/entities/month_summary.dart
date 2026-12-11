import 'package:equatable/equatable.dart';

/// Filter period tabs on the History screen (`Daily`, `Monthly`, `Annual`).
enum HistoryPeriod { daily, monthly, annual }

/// Summary card shown on `HistoryPage` matching `Payemt Jhistory.png`.
class MonthSummary extends Equatable {
  const MonthSummary({
    required this.id,
    required this.periodLabel,
    required this.totalCollected,
    required this.totalWithdrawn,
    required this.charges,
    required this.closingBalance,
    this.asOfDate,
    this.initiallyExpanded = true,
  });

  final String id;
  final String periodLabel; // e.g. "October", "August", "July"
  final String? asOfDate; // e.g. "30/11/2026"
  final int totalCollected; // whole UGX
  final int totalWithdrawn; // whole UGX
  final int charges; // whole UGX
  final int closingBalance; // whole UGX
  final bool initiallyExpanded;

  @override
  List<Object?> get props => [
        id,
        periodLabel,
        asOfDate,
        totalCollected,
        totalWithdrawn,
        charges,
        closingBalance,
        initiallyExpanded,
      ];
}
