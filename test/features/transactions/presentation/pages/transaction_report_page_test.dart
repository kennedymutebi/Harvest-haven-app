import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/empty_view.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/pages/transaction_report_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetTransactions getTransactions;
  late MockGetHistory getHistory;

  const sampleReport = TransactionReport(
    unreadNotifications: 3,
    entries: [
      TransactionEntry(
        id: '1',
        type: TransactionType.withdrawal,
        title: 'Withdraw',
        subtitle: 'Successfully',
        amount: 3000280,
        dateGroup: 'Today',
      ),
      TransactionEntry(
        id: '2',
        type: TransactionType.deposit,
        title: 'Deposit',
        amount: 2001200,
        dateGroup: 'Yesterday',
      ),
    ],
  );

  setUp(() {
    getTransactions = MockGetTransactions();
    getHistory = MockGetHistory();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    VoidCallback? onViewHistory,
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
    bloc.add(const TransactionsRequested());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<TransactionsBloc>.value(
            value: bloc,
            child: TransactionReportPage(onViewHistory: onViewHistory),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders grouped Today/Yesterday entries with UGX amounts',
      (tester) async {
    when(() => getTransactions())
        .thenAnswer((_) async => const Right(sampleReport));
    await pumpPage(tester);

    expect(find.text('Transaction report'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Withdraw'), findsOneWidget);
    expect(find.text('Successfully'), findsOneWidget);
    expect(find.text('UGX 3,000,280'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Deposit'), findsOneWidget);
    expect(find.text('UGX 2,001,200'), findsOneWidget);
  });

  testWidgets('shows ErrorView and retries cleanly', (tester) async {
    when(() => getTransactions())
        .thenAnswer((_) async => const Left(NetworkFailure()));
    await pumpPage(tester);

    expect(find.byType(ErrorView), findsOneWidget);

    when(() => getTransactions())
        .thenAnswer((_) async => const Right(sampleReport));
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Withdraw'), findsOneWidget);
  });

  testWidgets('shows EmptyView when report has no entries', (tester) async {
    when(() => getTransactions()).thenAnswer(
      (_) async => const Right(TransactionReport(entries: [])),
    );
    await pumpPage(tester);

    expect(find.byType(EmptyView), findsOneWidget);
  });

  testWidgets('renders cleanly on compact 360x640 Android viewport',
      (tester) async {
    when(() => getTransactions())
        .thenAnswer((_) async => const Right(sampleReport));
    await pumpPage(
      tester,
      onViewHistory: () {},
      physicalSize: const Size(1080, 1920),
    );

    expect(find.text('UGX 3,000,280'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
