import 'package:harvest_haven_mobile/features/home/data/datasources/home_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/home/data/models/dashboard_summary_model.dart';

/// Hard-coded numbers from the Figma design.
class HomeFakeDataSource implements HomeRemoteDataSource {
  HomeFakeDataSource({this.delay = const Duration(milliseconds: 600)});
  final Duration delay;

  @override
  Future<DashboardSummaryModel> getDashboard() async {
    await Future<void>.delayed(delay);
    return const DashboardSummaryModel(
      displayName: 'Gega',
      totalBalance: 484010,
      changePercent: 48.70,
      withdrawals: 400000,
      charges: 1490,
      deposits: 560000,
      lastMonth: 325500,
      thisMonth: 560000,
      targetName: 'school fee',
      targetProgress: 0.36,
      receivedToday: 20000,
      withdrawnToday: 20350,
      unreadNotifications: 3,
    );
  }
}