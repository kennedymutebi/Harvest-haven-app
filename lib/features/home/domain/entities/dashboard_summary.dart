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

  DashboardSummary copyWith({
    String? displayName,
    int? totalBalance,
    double? changePercent,
    int? withdrawals,
    int? charges,
    int? deposits,
    int? lastMonth,
    int? thisMonth,
    String? targetName,
    double? targetProgress,
    int? receivedToday,
    int? withdrawnToday,
    int? unreadNotifications,
  }) =>
      DashboardSummary(
        displayName: displayName ?? this.displayName,
        totalBalance: totalBalance ?? this.totalBalance,
        changePercent: changePercent ?? this.changePercent,
        withdrawals: withdrawals ?? this.withdrawals,
        charges: charges ?? this.charges,
        deposits: deposits ?? this.deposits,
        lastMonth: lastMonth ?? this.lastMonth,
        thisMonth: thisMonth ?? this.thisMonth,
        targetName: targetName ?? this.targetName,
        targetProgress: targetProgress ?? this.targetProgress,
        receivedToday: receivedToday ?? this.receivedToday,
        withdrawnToday: withdrawnToday ?? this.withdrawnToday,
        unreadNotifications: unreadNotifications ?? this.unreadNotifications,
      );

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