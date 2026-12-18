import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/dashboard_summary.dart';

class DashboardSummaryModel extends DashboardSummary {
  const DashboardSummaryModel({
    required super.displayName,
    required super.totalBalance,
    required super.changePercent,
    required super.withdrawals,
    required super.charges,
    required super.deposits,
    required super.lastMonth,
    required super.thisMonth,
    required super.targetName,
    required super.targetProgress,
    required super.receivedToday,
    required super.withdrawnToday,
    required super.unreadNotifications,
  });

  /// Backend contract (`GET /api/mobile/dashboard/`).
  /// Safely handles ints, doubles, numeric strings (e.g. `"1000.00"`), and nulls.
  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      displayName: JsonParsers.parseString(json['display_name']),
      totalBalance: JsonParsers.parseInt(json['total_balance']),
      changePercent: JsonParsers.parseDouble(json['change_percent']),
      withdrawals: JsonParsers.parseInt(json['withdrawals']),
      charges: JsonParsers.parseInt(json['charges']),
      deposits: JsonParsers.parseInt(json['deposits']),
      lastMonth: JsonParsers.parseInt(json['last_month']),
      thisMonth: JsonParsers.parseInt(json['this_month']),
      targetName: JsonParsers.parseString(json['target_name']),
      targetProgress: JsonParsers.parseDouble(json['target_progress']),
      receivedToday: JsonParsers.parseInt(json['received_today']),
      withdrawnToday: JsonParsers.parseInt(json['withdrawn_today']),
      unreadNotifications: JsonParsers.parseInt(json['unread_notifications']),
    );
  }
}
