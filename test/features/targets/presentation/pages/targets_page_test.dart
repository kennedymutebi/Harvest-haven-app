import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/empty_view.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/bloc/targets_bloc.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/pages/targets_page.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/widgets/consolidated_progress_card.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetTargets getTargets;
  late MockCreateTarget createTarget;
  late MockSaveTargetDraft saveTargetDraft;

  final overview = TargetsOverview(
    unreadNotifications: 3,
    targets: [
      SavingsTarget(
        id: 't-1',
        name: 'School Fees 2025',
        savedAmount: 2800,
        targetAmount: 3500,
        category: TargetCategory.education,
        targetDate: DateTime(2026, 9, 15),
        statusCaption: 'reached',
      ),
      const SavingsTarget(
        id: 't-2',
        name: 'Emergency Fund',
        savedAmount: 7200,
        targetAmount: 10000,
        category: TargetCategory.emergency,
        statusCaption: 'secured',
      ),
    ],
  );

  setUp(() {
    getTargets = MockGetTargets();
    createTarget = MockCreateTarget();
    saveTargetDraft = MockSaveTargetDraft();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    VoidCallback? onNewTarget,
    Size physicalSize = const Size(1290, 2796),
  }) async {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final bloc = TargetsBloc(
      getTargets: getTargets,
      createTarget: createTarget,
      saveTargetDraft: saveTargetDraft,
    );
    addTearDown(bloc.close);
    bloc.add(const TargetsRequested());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<TargetsBloc>.value(
            value: bloc,
            child: TargetsPage(
              onNewTarget: onNewTarget ?? () {},
              now: () => DateTime(2026, 8, 4),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders consolidated progress card, filters, and target cards',
      (tester) async {
    when(() => getTargets()).thenAnswer((_) async => Right(overview));
    var tappedNew = false;
    await pumpPage(tester, onNewTarget: () => tappedNew = true);

    expect(find.text('Savings Targets'), findsOneWidget);
    expect(find.byType(ConsolidatedProgressCard), findsOneWidget);
    expect(find.text('74% Total Progress'), findsOneWidget);
    expect(find.text('All (2)'), findsOneWidget);
    expect(find.text('In Progress (2)'), findsOneWidget);
    expect(find.text('Completed (0)'), findsOneWidget);
    expect(find.text('School Fees 2025'), findsOneWidget);
    expect(find.text('Emergency Fund'), findsOneWidget);

    await tester.tap(find.text('New Savings Target'));
    expect(tappedNew, isTrue);

    // Filter to Completed (0) shows EmptyView.
    final completedChip = find.text('Completed (0)');
    await tester.ensureVisible(completedChip);
    await tester.tap(completedChip);
    await tester.pump();
    expect(find.byType(EmptyView), findsOneWidget);
  });

  testWidgets('shows ErrorView on failure and retries cleanly', (tester) async {
    when(() => getTargets())
        .thenAnswer((_) async => const Left(NetworkFailure()));
    await pumpPage(tester);

    expect(find.byType(ErrorView), findsOneWidget);
    when(() => getTargets()).thenAnswer((_) async => Right(overview));

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('School Fees 2025'), findsOneWidget);
  });

  testWidgets('renders cleanly on compact 360x640 Android viewport',
      (tester) async {
    when(() => getTargets()).thenAnswer((_) async => Right(overview));
    await pumpPage(tester, physicalSize: const Size(1080, 1920));

    expect(find.text('School Fees 2025'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
