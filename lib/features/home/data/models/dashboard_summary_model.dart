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

  /// ASSUMED contract, adjust to the real API (snake_case keys).
  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    int whole(String key) => (json[key] as num).toInt();

    return DashboardSummaryModel(
      displayName: json['display_name'] as String,
      totalBalance: whole('total_balance'),
      changePercent: (json['change_percent'] as num).toDouble(),
      withdrawals: whole('withdrawals'),
      charges: whole('charges'),
      deposits: whole('deposits'),
      lastMonth: whole('last_month'),
      thisMonth: whole('this_month'),
      targetName: json['target_name'] as String,
      targetProgress: (json['target_progress'] as num).toDouble(),
      receivedToday: whole('received_today'),
      withdrawnToday: whole('withdrawn_today'),
      unreadNotifications: whole('unread_notifications'),
    );
  }
}