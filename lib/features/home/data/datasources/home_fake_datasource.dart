import 'package:harvest_haven_mobile/features/home/data/datasources/home_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/home/data/models/dashboard_summary_model.dart';
import 'package:harvest_haven_mobile/features/home/data/models/home_analytics_model.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';
import 'package:harvest_haven_mobile/features/targets/data/datasources/targets_fake_datasource.dart';

/// DEVELOPMENT SAMPLE DATA — used only when `Env.useFakeApi == true`.
/// Numbers mirror the official Figma Home & Analytics designs.
class HomeFakeDataSource implements HomeRemoteDataSource {
  HomeFakeDataSource({
    this.delay = const Duration(milliseconds: 600),
    TargetsFakeDataSource? targetsSource,
  }) : _targetsSource = targetsSource;

  final Duration delay;
  final TargetsFakeDataSource? _targetsSource;

  @override
  Future<DashboardSummaryModel> getDashboard() async {
    await Future<void>.delayed(delay);
    final primary = _targetsSource?.primaryTarget;
    final targetName =
        _targetsSource == null ? 'school fee' : (primary?.name ?? '');
    final targetProgress =
        _targetsSource == null ? 0.36 : (primary?.progress ?? 0.0);

    return DashboardSummaryModel(
      displayName: 'Gega',
      totalBalance: 484010,
      changePercent: 48.70,
      withdrawals: 400000,
      charges: 1490,
      deposits: 560000,
      lastMonth: 325500,
      thisMonth: 560000,
      targetName: targetName,
      targetProgress: targetProgress,
      receivedToday: 20000,
      withdrawnToday: 20350,
      unreadNotifications: 3,
    );
  }

  @override
  Future<HomeAnalyticsModel> getAnalytics() async {
    await Future<void>.delayed(delay);
    // DEVELOPMENT SAMPLE DATA matching Figma Transaction Report#2.png.
    return const HomeAnalyticsModel(
      totalSavingThisMonth: 5300000,
      balance: 1000,
      selectedMonth: 'Apr',
      unreadNotifications: 3,
      balanceSeries: [
        MonthlyBalancePoint(month: 'Jan', low: 25, mid: 45, high: 65),
        MonthlyBalancePoint(month: 'Feb', low: 15, mid: 48, high: 80),
        MonthlyBalancePoint(month: 'Mar', low: 10, mid: 52, high: 95),
        MonthlyBalancePoint(month: 'Apr', low: 22, mid: 45, high: 72),
        MonthlyBalancePoint(month: 'May', low: 28, mid: 44, high: 58),
        MonthlyBalancePoint(month: 'Jun', low: 18, mid: 48, high: 82),
      ],
      monthlySavings: [
        MonthlySavingPoint(month: 'JAN', amount: 370),
        MonthlySavingPoint(month: 'FEB', amount: 495),
        MonthlySavingPoint(month: 'MAR', amount: 265),
        MonthlySavingPoint(month: 'APR', amount: 305),
        MonthlySavingPoint(month: 'MAY', amount: 555),
        MonthlySavingPoint(month: 'JUN', amount: 305),
      ],
    );
  }
}
