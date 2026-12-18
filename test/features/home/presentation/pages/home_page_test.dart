import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/core/widgets/loading_view.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/dashboard_summary.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/home_cubit.dart';
import 'package:harvest_haven_mobile/features/home/presentation/pages/home_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockGetDashboard getDashboard;

  setUp(() => getDashboard = MockGetDashboard());

  void stubSuccess() => when(() => getDashboard()).thenAnswer((_) async =>
      const Right<Failure, DashboardSummary>(sampleDashboard));

  void stubFailure() => when(() => getDashboard()).thenAnswer(
      (_) async => const Left<Failure, DashboardSummary>(NetworkFailure()));

  Future<void> pumpPage(
    WidgetTester tester, {
    bool load = true,
    VoidCallback? onViewReport,
    VoidCallback? onViewSavings,
    VoidCallback? onViewWithdrawals,
    VoidCallback? onViewAnalytics,
    Size physicalSize = const Size(1290, 2796),
  }) async {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final cubit = HomeCubit(getDashboard: getDashboard);
    addTearDown(cubit.close);
    if (load) await cubit.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<HomeCubit>.value(
            value: cubit,
            child: HomePage(
              now: () => DateTime(2026, 11, 13, 9),
              onViewReport: onViewReport ?? () {},
              onViewSavings: onViewSavings ?? () {},
              onViewWithdrawals: onViewWithdrawals ?? () {},
              onViewAnalytics: onViewAnalytics,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pump();
  }

  testWidgets('shows the greeting, balance and change', (tester) async {
    stubSuccess();
    await pumpPage(tester);

    expect(find.text('Good Morning,\nGega!'), findsOneWidget);
    expect(find.text('UGX 484,010'), findsOneWidget);
    expect(find.text('+48.70%'), findsOneWidget);
  });

  testWidgets('shows the small stat tiles', (tester) async {
    stubSuccess();
    await pumpPage(tester);

    expect(find.text('Withdrawals'), findsOneWidget);
    expect(find.text('400,000'), findsOneWidget);
    expect(find.text('1,490'), findsOneWidget);
    expect(find.text('325,500'), findsOneWidget);
  });

  testWidgets('shows the performance ring and the money cards',
      (tester) async {
    stubSuccess();
    await pumpPage(tester);

    expect(find.text('36%'), findsOneWidget);
    expect(find.text('36% collected for the school fee target'),
        findsOneWidget);
    expect(find.byKey(const Key('money_received')), findsOneWidget);
    expect(find.text('20,000'), findsOneWidget);
    expect(find.byKey(const Key('money_withdrawn')), findsOneWidget);
    expect(find.text('20,350'), findsOneWidget);
  });

  testWidgets('shows a loader before the data arrives', (tester) async {
    stubSuccess();
    await pumpPage(tester, load: false);

    expect(find.byType(LoadingView), findsOneWidget);
  });

  testWidgets('shows the error and Retry loads the data again',
      (tester) async {
    stubFailure();
    await pumpPage(tester);

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('No internet connection'), findsOneWidget);

    stubSuccess();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Good Morning,\nGega!'), findsOneWidget);
  });

  testWidgets('the three links call their callbacks', (tester) async {
    stubSuccess();
    var report = 0;
    var savings = 0;
    var withdrawals = 0;
    await pumpPage(
      tester,
      onViewReport: () => report++,
      onViewSavings: () => savings++,
      onViewWithdrawals: () => withdrawals++,
    );

    await tapVisible(tester, find.text('View report'));
    await tapVisible(tester, find.text('View savings'));
    await tapVisible(tester, find.text('View withdrawals'));

    expect([report, savings, withdrawals], [1, 1, 1]);
  });

  testWidgets('tapping Last month or This month calls onViewAnalytics',
      (tester) async {
    stubSuccess();
    var analyticsTaps = 0;
    await pumpPage(tester, onViewAnalytics: () => analyticsTaps++);

    await tapVisible(tester, find.byKey(const Key('metric_last_month')));
    await tapVisible(tester, find.byKey(const Key('metric_this_month')));

    expect(analyticsTaps, 2);
  });

  testWidgets('renders cleanly on compact 360x640 Android viewport',
      (tester) async {
    stubSuccess();
    await pumpPage(tester, physicalSize: const Size(1080, 1920));

    expect(find.text('UGX 484,010'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows clean empty state when no active savings target exists',
      (tester) async {
    when(() => getDashboard()).thenAnswer(
      (_) async => Right<Failure, DashboardSummary>(
        sampleDashboard.copyWith(targetName: '', targetProgress: 0.0),
      ),
    );
    await pumpPage(tester);

    expect(find.text('0%'), findsOneWidget);
    expect(find.text('No active savings target'), findsOneWidget);
    expect(find.textContaining('collected for the'), findsNothing);
    // Real balances stay visible and unchanged.
    expect(find.text('UGX 484,010'), findsOneWidget);
  });
}