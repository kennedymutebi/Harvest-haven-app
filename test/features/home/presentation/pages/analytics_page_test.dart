import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/core/widgets/loading_view.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/analytics_cubit.dart';
import 'package:harvest_haven_mobile/features/home/presentation/pages/analytics_page.dart';
import 'package:harvest_haven_mobile/features/home/presentation/widgets/balance_bar_chart.dart';
import 'package:harvest_haven_mobile/features/home/presentation/widgets/monthly_savings_chart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetHomeAnalytics getHomeAnalytics;

  const sampleAnalytics = HomeAnalytics(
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

  setUp(() => getHomeAnalytics = MockGetHomeAnalytics());

  void stubSuccess() => when(() => getHomeAnalytics()).thenAnswer(
        (_) async => const Right<Failure, HomeAnalytics>(sampleAnalytics),
      );

  void stubFailure() => when(() => getHomeAnalytics()).thenAnswer(
        (_) async => const Left<Failure, HomeAnalytics>(NetworkFailure()),
      );

  Future<void> pumpPage(
    WidgetTester tester, {
    bool load = true,
    Size physicalSize = const Size(1290, 2796),
  }) async {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final cubit = AnalyticsCubit(getHomeAnalytics: getHomeAnalytics);
    addTearDown(cubit.close);
    if (load) await cubit.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<AnalyticsCubit>.value(
            value: cubit,
            child: const AnalyticsPage(),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders summary card, Balance chart, and Monthly Savings chart',
      (tester) async {
    stubSuccess();
    await pumpPage(tester);

    expect(find.text('Total saving this month'), findsOneWidget);
    expect(find.text('UGX 5,300,000'), findsOneWidget);
    expect(find.text('Balance'), findsOneWidget);
    expect(find.text('UGX 1,000'), findsOneWidget);
    expect(find.text('Monthly Savings'), findsOneWidget);
    expect(find.byType(BalanceBarChart), findsOneWidget);
    expect(find.byType(MonthlySavingsChart), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows LoadingView before data arrives', (tester) async {
    stubSuccess();
    await pumpPage(tester, load: false);

    expect(find.byType(LoadingView), findsOneWidget);
  });

  testWidgets('shows ErrorView on failure and retries cleanly', (tester) async {
    stubFailure();
    await pumpPage(tester);

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('No internet connection'), findsOneWidget);

    stubSuccess();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('UGX 5,300,000'), findsOneWidget);
  });

  testWidgets('renders cleanly on compact 360x640 Android viewport',
      (tester) async {
    stubSuccess();
    await pumpPage(tester, physicalSize: const Size(1080, 1920));

    expect(find.byType(BalanceBarChart), findsOneWidget);
    expect(find.byType(MonthlySavingsChart), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
