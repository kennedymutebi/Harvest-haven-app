import 'package:equatable/equatable.dart';

/// A single month's balance range point for the Balance bar chart.
class MonthlyBalancePoint extends Equatable {
  const MonthlyBalancePoint({
    required this.month,
    required this.low,
    required this.mid,
    required this.high,
  });

  final String month; // e.g. "Jan"
  final double low; // lower range bound (0..100 scale or amount)
  final double mid; // split between dark-green and mint-green segments
  final double high; // upper range bound

  @override
  List<Object?> get props => [month, low, mid, high];
}

/// A single month's total savings entry for the Monthly Savings bar chart.
class MonthlySavingPoint extends Equatable {
  const MonthlySavingPoint({
    required this.month,
    required this.amount,
  });

  final String month; // e.g. "JAN"
  final int amount; // in UGX (or chart unit)

  @override
  List<Object?> get props => [month, amount];
}

/// Analytics summary powering the Home Analytics screen.
class HomeAnalytics extends Equatable {
  const HomeAnalytics({
    required this.totalSavingThisMonth,
    required this.balance,
    required this.selectedMonth,
    required this.unreadNotifications,
    required this.balanceSeries,
    required this.monthlySavings,
  });

  final int totalSavingThisMonth;
  final int balance;
  final String selectedMonth; // e.g. "Apr"
  final int unreadNotifications;
  final List<MonthlyBalancePoint> balanceSeries;
  final List<MonthlySavingPoint> monthlySavings;

  @override
  List<Object?> get props => [
        totalSavingThisMonth,
        balance,
        selectedMonth,
        unreadNotifications,
        balanceSeries,
        monthlySavings,
      ];
}
