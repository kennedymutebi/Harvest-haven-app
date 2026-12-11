import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/home/data/models/dashboard_summary_model.dart';
import 'package:harvest_haven_mobile/features/home/data/models/home_analytics_model.dart';
import 'package:harvest_haven_mobile/features/home/data/repositories/home_repository_impl.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/dashboard_summary.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockHomeRemoteDataSource remote;
  late HomeRepositoryImpl repo;

  const model = DashboardSummaryModel(
    displayName: 'Gega',
    totalBalance: 484010,
    changePercent: 48.7,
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

  setUp(() {
    remote = MockHomeRemoteDataSource();
    repo = HomeRepositoryImpl(remote: remote);
  });

  test('returns the summary on success', () async {
    when(() => remote.getDashboard()).thenAnswer((_) async => model);

    final result = await repo.getDashboard();

    expect(result, const Right<Failure, DashboardSummary>(model));
  });

  test('maps NetworkException to NetworkFailure', () async {
    when(() => remote.getDashboard())
        .thenThrow(const NetworkException('offline'));

    final result = await repo.getDashboard();

    expect(result,
        const Left<Failure, DashboardSummary>(NetworkFailure('offline')));
  });

  test('maps ServerException to ServerFailure', () async {
    when(() => remote.getDashboard()).thenThrow(const ServerException('boom'));

    final result = await repo.getDashboard();

    expect(result,
        const Left<Failure, DashboardSummary>(ServerFailure('boom')));
  });

  test('maps UnauthorizedException to UnauthorizedFailure', () async {
    when(() => remote.getDashboard())
        .thenThrow(const UnauthorizedException('expired'));

    final result = await repo.getDashboard();

    expect(
        result,
        const Left<Failure, DashboardSummary>(
            UnauthorizedFailure('expired')));
  });

  test('getAnalytics returns analytics model on success', () async {
    const analyticsModel = HomeAnalyticsModel(
      totalSavingThisMonth: 5300000,
      balance: 1000,
      selectedMonth: 'Apr',
      unreadNotifications: 3,
      balanceSeries: [],
      monthlySavings: [],
    );
    when(() => remote.getAnalytics()).thenAnswer((_) async => analyticsModel);

    final result = await repo.getAnalytics();

    expect(result, const Right<Failure, HomeAnalytics>(analyticsModel));
  });

  test('getAnalytics maps UnimplementedError to ServerFailure', () async {
    when(() => remote.getAnalytics())
        .thenThrow(UnimplementedError('pending endpoint'));

    final result = await repo.getAnalytics();

    expect(
      result,
      const Left<Failure, HomeAnalytics>(ServerFailure('pending endpoint')),
    );
  });
}