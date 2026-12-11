import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/bloc/savings_bloc.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/pages/withdrawals_page.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/widgets/savings_summary_banner.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetSavings getSavings;
  late MockGetWithdrawals getWithdrawals;

  final sampleLedger = SavingsLedger(
    totalAmount: 20350000,
    unreadNotifications: 3,
    entries: [
      SavingEntry(id: '1', date: DateTime(2026, 10, 4), amount: 500000),
      SavingEntry(id: '2', date: DateTime(2026, 10, 5), amount: 300000),
    ],
  );

  setUp(() {
    getSavings = MockGetSavings();
    getWithdrawals = MockGetWithdrawals();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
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
    bloc.add(const WithdrawalsRequested());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<SavingsBloc>.value(
            value: bloc,
            child: const WithdrawalsPage(),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders red Withdrawals header, banner, and UGX entries',
      (tester) async {
    when(() => getWithdrawals()).thenAnswer((_) async => Right(sampleLedger));
    await pumpPage(tester);

    final title = tester.widget<Text>(find.text('Withdrawals'));
    expect(title.style?.color, AppColors.danger);
    final banner = tester
        .widget<SavingsSummaryBanner>(find.byType(SavingsSummaryBanner));
    expect(banner.background, AppColors.danger);
    expect(find.text('Total withdrawn'), findsOneWidget);
    expect(find.text('UGX 20,350,000'), findsOneWidget);
    expect(find.text('Date of withdrawal'), findsOneWidget);
    expect(find.text('4th/ Oct/ 2026'), findsOneWidget);
    expect(find.text('UGX 500,000'), findsOneWidget);
  });

  testWidgets('shows ErrorView on failure and retries', (tester) async {
    when(() => getWithdrawals())
        .thenAnswer((_) async => const Left(ServerFailure('API pending')));
    await pumpPage(tester);

    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('API pending'), findsOneWidget);

    when(() => getWithdrawals()).thenAnswer((_) async => Right(sampleLedger));
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('UGX 20,350,000'), findsOneWidget);
  });

  testWidgets('renders cleanly on compact 360x640 Android viewport',
      (tester) async {
    when(() => getWithdrawals()).thenAnswer((_) async => Right(sampleLedger));
    await pumpPage(tester, physicalSize: const Size(1080, 1920));

    expect(find.text('UGX 20,350,000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
