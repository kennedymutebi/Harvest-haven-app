import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/empty_view.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/core/widgets/loading_view.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/bloc/savings_bloc.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/pages/savings_page.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/widgets/savings_summary_banner.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetSavings getSavings;
  late MockGetWithdrawals getWithdrawals;

  final sampleLedger = SavingsLedger(
    totalAmount: 3200000,
    unreadNotifications: 3,
    entries: [
      SavingEntry(id: '1', date: DateTime(2026, 10, 4), amount: 500000),
      SavingEntry(id: '2', date: DateTime(2026, 10, 1), amount: 250000),
    ],
  );

  setUp(() {
    getSavings = MockGetSavings();
    getWithdrawals = MockGetWithdrawals();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    bool triggerLoad = true,
    Size physicalSize = const Size(1290, 2796),
  }) async {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final bloc = SavingsBloc(
      getSavings: getSavings,
      getWithdrawals: getWithdrawals,
    );
    addTearDown(bloc.close);
    if (triggerLoad) bloc.add(const SavingsRequested());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<SavingsBloc>.value(
            value: bloc,
            child: const SavingsPage(),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders banner, UGX total, formatted dates, and rows',
      (tester) async {
    when(() => getSavings()).thenAnswer((_) async => Right(sampleLedger));
    await pumpPage(tester);

    expect(find.text('Savings'), findsOneWidget);
    expect(find.byType(SavingsSummaryBanner), findsOneWidget);
    expect(find.text('Total saving'), findsOneWidget);
    expect(find.text('UGX 3,200,000'), findsOneWidget);
    expect(find.text('Date of saving'), findsOneWidget);
    expect(find.text('4th/ Oct/ 2026'), findsOneWidget);
    expect(find.text('1st/ Oct/ 2026'), findsOneWidget);
    expect(find.text('UGX 500,000'), findsOneWidget);
    expect(find.text('UGX 250,000'), findsOneWidget);
  });

  testWidgets('shows LoadingView before load completes', (tester) async {
    when(() => getSavings()).thenAnswer((_) async => Right(sampleLedger));
    await pumpPage(tester, triggerLoad: false);

    expect(find.byType(LoadingView), findsOneWidget);
  });

  testWidgets('shows ErrorView and retries cleanly', (tester) async {
    when(() => getSavings())
        .thenAnswer((_) async => const Left(NetworkFailure()));
    await pumpPage(tester);

    expect(find.byType(ErrorView), findsOneWidget);
    when(() => getSavings()).thenAnswer((_) async => Right(sampleLedger));

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('UGX 3,200,000'), findsOneWidget);
  });

  testWidgets('shows EmptyView when entries list is empty', (tester) async {
    when(() => getSavings()).thenAnswer(
      (_) async => const Right(SavingsLedger(totalAmount: 0, entries: [])),
    );
    await pumpPage(tester);

    expect(find.byType(EmptyView), findsOneWidget);
  });

  testWidgets('renders cleanly on compact 360x640 Android viewport',
      (tester) async {
    when(() => getSavings()).thenAnswer((_) async => Right(sampleLedger));
    await pumpPage(tester, physicalSize: const Size(1080, 1920));

    expect(find.text('UGX 3,200,000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
