import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';

/// Data model for [HomeAnalytics].
///
/// Expected JSON shape once the Django REST API analytics endpoint is defined:
/// ```json
/// {
///   "total_saving_this_month": 5300000,
///   "balance": 1000,
///   "selected_month": "Apr",
///   "unread_notifications": 3,
///   "balance_series": [
///     { "month": "Jan", "low": 20, "mid": 45, "high": 65 }
///   ],
///   "monthly_savings": [
///     { "month": "JAN", "amount": 370 }
///   ]
/// }
/// ```
class HomeAnalyticsModel extends HomeAnalytics {
  const HomeAnalyticsModel({
    required super.totalSavingThisMonth,
    required super.balance,
    required super.selectedMonth,
    required super.unreadNotifications,
    required super.balanceSeries,
    required super.monthlySavings,
  });

  factory HomeAnalyticsModel.fromJson(Map<String, dynamic> json) {
    final rawBalance = (json['balance_series'] as List<dynamic>? ?? const []);
    final rawSavings = (json['monthly_savings'] as List<dynamic>? ?? const []);

    return HomeAnalyticsModel(
      totalSavingThisMonth: (json['total_saving_this_month'] as num).toInt(),
      balance: (json['balance'] as num).toInt(),
      selectedMonth: (json['selected_month'] as String?) ?? '',
      unreadNotifications:
          ((json['unread_notifications'] as num?) ?? 0).toInt(),
      balanceSeries: rawBalance
          .map(
            (e) => MonthlyBalancePoint(
              month: (e as Map<String, dynamic>)['month'] as String,
              low: (e['low'] as num).toDouble(),
              mid: (e['mid'] as num).toDouble(),
              high: (e['high'] as num).toDouble(),
            ),
          )
          .toList(growable: false),
      monthlySavings: rawSavings
          .map(
            (e) => MonthlySavingPoint(
              month: (e as Map<String, dynamic>)['month'] as String,
              amount: (e['amount'] as num).toInt(),
            ),
          )
          .toList(growable: false),
    );
  }
}
