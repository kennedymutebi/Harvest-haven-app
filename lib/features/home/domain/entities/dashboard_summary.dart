import 'package:equatable/equatable.dart';

class DashboardSummary extends Equatable {
  const DashboardSummary({
    required this.displayName,
    required this.totalBalance,
    required this.changePercent,
    required this.withdrawals,
    required this.charges,
    required this.deposits,
    required this.lastMonth,
    required this.thisMonth,
    required this.targetName,
    required this.targetProgress,
    required this.receivedToday,
    required this.withdrawnToday,
    required this.unreadNotifications,
  });

  final String displayName;
  final int totalBalance;
  final double changePercent; // 48.7 means +48.70%
  final int withdrawals;
  final int charges;
  final int deposits;
  final int lastMonth;
  final int thisMonth;
  final String targetName; // e.g. "school fee"
  final double targetProgress; // 0.0 to 1.0
  final int receivedToday;
  final int withdrawnToday;
  final int unreadNotifications;

  @override
  List<Object?> get props => [
        displayName,
        totalBalance,
        changePercent,
        withdrawals,
        charges,
        deposits,
        lastMonth,
        thisMonth,
        targetName,
        targetProgress,
        receivedToday,
        withdrawnToday,
        unreadNotifications,
      ];
}