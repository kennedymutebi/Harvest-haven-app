import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';

/// Data model for [HomeAnalytics] (`GET /api/mobile/analytics/`).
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
    final rawBalance =
        JsonParsers.extractMapList(json, const ['balance_series']);
    final rawSavings =
        JsonParsers.extractMapList(json, const ['monthly_savings']);

    return HomeAnalyticsModel(
      totalSavingThisMonth: JsonParsers.parseInt(json['total_saving_this_month']),
      balance: JsonParsers.parseInt(json['balance']),
      selectedMonth: JsonParsers.parseString(json['selected_month']),
      unreadNotifications: JsonParsers.parseInt(json['unread_notifications']),
      balanceSeries: rawBalance
          .map(
            (e) => MonthlyBalancePoint(
              month: JsonParsers.parseString(e['month']),
              low: JsonParsers.parseDouble(e['low']),
              mid: JsonParsers.parseDouble(e['mid']),
              high: JsonParsers.parseDouble(e['high']),
            ),
          )
          .toList(growable: false),
      monthlySavings: rawSavings
          .map(
            (e) => MonthlySavingPoint(
              month: JsonParsers.parseString(e['month']),
              amount: JsonParsers.parseInt(e['amount']),
            ),
          )
          .toList(growable: false),
    );
  }
}
