import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/pages/history_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetTransactions getTransactions;
  late MockGetHistory getHistory;

  const monthlySummaries = [
    MonthSummary(
      id: 'oct-2026',
      periodLabel: 'October',
      asOfDate: '30/11/2026',
      totalCollected: 500000,
      totalWithdrawn: 20000,
      charges: 3000,
      closingBalance: 487000,
    ),
    MonthSummary(
      id: 'jul-2026',
      periodLabel: 'July',
      totalCollected: 420000,
      totalWithdrawn: 15000,
      charges: 2500,
      closingBalance: 402500,
      initiallyExpanded: false,
    ),
  ];

  const annualSummaries = [
    MonthSummary(
      id: '2026',
      periodLabel: '2026',
      asOfDate: '30/11/2026',
      totalCollected: 5600000,
      totalWithdrawn: 400000,
      charges: 36000,
      closingBalance: 5164000,
    ),
  ];

  setUp(() {
    getTransactions = MockGetTransactions();
    getHistory = MockGetHistory();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    Size physicalSize = const Size(1290, 2796),
  }) async {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final bloc = TransactionsBloc(
      getTransactions: getTransactions,
      getHistory: getHistory,
    );
    addTearDown(bloc.close);
    bloc.add(const HistoryRequested(HistoryPeriod.monthly));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<TransactionsBloc>.value(
            value: bloc,
            child: const HistoryPage(),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders Daily/Monthly/Annual tabs and summary cards in UGX',
      (tester) async {
    when(() => getHistory(HistoryPeriod.monthly))
        .thenAnswer((_) async => const Right(monthlySummaries));
    await pumpPage(tester);

    expect(find.text('History'), findsOneWidget);
    expect(find.text('Daily'), findsOneWidget);
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Annual'), findsOneWidget);
    expect(find.text('October'), findsOneWidget);
    expect(find.text('30/11/2026'), findsOneWidget);
    expect(find.text('UGX 500,000'), findsOneWidget);
    expect(find.text('UGX 20,000'), findsOneWidget);
    expect(find.text('UGX 3,000'), findsOneWidget);
    expect(find.text('UGX 487,000'), findsOneWidget);

    // Collapsed July card expands on tap.
    expect(find.text('UGX 420,000'), findsNothing);
    await tester.tap(find.byKey(const Key('history_card_header_jul-2026')));
    await tester.pump();
    expect(find.text('UGX 420,000'), findsOneWidget);
  });

  testWidgets('tapping Annual tab requests annual history', (tester) async {
    when(() => getHistory(HistoryPeriod.monthly))
        .thenAnswer((_) async => const Right(monthlySummaries));
    when(() => getHistory(HistoryPeriod.annual))
        .thenAnswer((_) async => const Right(annualSummaries));
    await pumpPage(tester);

    await tester.tap(find.text('Annual'));
    await tester.pump();
    await tester.pump();

    expect(find.text('2026'), findsOneWidget);
    expect(find.text('UGX 5,600,000'), findsOneWidget);
  });

  testWidgets('shows ErrorView on failure and retries cleanly', (tester) async {
    when(() => getHistory(HistoryPeriod.monthly))
        .thenAnswer((_) async => const Left(ServerFailure('API pending')));
    await pumpPage(tester);

    expect(find.byType(ErrorView), findsOneWidget);
    when(() => getHistory(HistoryPeriod.monthly))
        .thenAnswer((_) async => const Right(monthlySummaries));

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('October'), findsOneWidget);
  });

  testWidgets('renders cleanly on compact 360x640 Android viewport',
      (tester) async {
    when(() => getHistory(HistoryPeriod.monthly))
        .thenAnswer((_) async => const Right(monthlySummaries));
    await pumpPage(tester, physicalSize: const Size(1080, 1920));

    expect(find.text('UGX 500,000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
