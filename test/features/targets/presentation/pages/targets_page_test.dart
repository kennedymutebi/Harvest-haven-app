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
  late MockUpdateTarget updateTarget;
  late MockDeleteTarget deleteTarget;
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
    updateTarget = MockUpdateTarget();
    deleteTarget = MockDeleteTarget();
    saveTargetDraft = MockSaveTargetDraft();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    VoidCallback? onNewTarget,
    ValueChanged<SavingsTarget>? onEditTarget,
    Size physicalSize = const Size(1290, 2796),
  }) async {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final bloc = TargetsBloc(
      getTargets: getTargets,
      createTarget: createTarget,
      updateTarget: updateTarget,
      deleteTarget: deleteTarget,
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
              onEditTarget: onEditTarget,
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

  testWidgets('shows visible Edit and Delete actions with confirm dialog and no add-money button',
      (tester) async {
    when(() => getTargets()).thenAnswer((_) async => Right(overview));
    when(() => deleteTarget('t-1'))
        .thenAnswer((_) async => const Right(unit));

    SavingsTarget? edited;
    await pumpPage(tester, onEditTarget: (t) => edited = t);

    // No add-money / contribute button anywhere on targets
    expect(find.textContaining('Contribute'), findsNothing);
    expect(find.textContaining('Add Money'), findsNothing);

    // Percentage progress is shown
    expect(find.text('80% reached'), findsOneWidget);

    // Visible Edit button opens edit callback
    final editBtn = find.byKey(const Key('target_edit_t-1'));
    expect(editBtn, findsOneWidget);
    await tester.ensureVisible(editBtn);
    await tester.tap(editBtn);
    await tester.pump();
    expect(edited?.id, 't-1');

    // Visible Delete button opens confirmation dialog and deletes on confirm
    when(() => getTargets()).thenAnswer(
      (_) async => Right(TargetsOverview(targets: [overview.targets[1]])),
    );
    final deleteBtn = find.byKey(const Key('target_delete_t-1'));
    await tester.ensureVisible(deleteBtn);
    await tester.tap(deleteBtn);
    await tester.pumpAndSettle();

    expect(find.text('Delete Target'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm_delete_button')));
    await tester.pumpAndSettle();

    verify(() => deleteTarget('t-1')).called(1);
    expect(find.text('School Fees 2025'), findsNothing);
    expect(find.text('Emergency Fund'), findsOneWidget);
  });
}
