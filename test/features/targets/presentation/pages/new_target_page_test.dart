import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/bloc/targets_bloc.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/pages/new_target_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetTargets getTargets;
  late MockCreateTarget createTarget;
  late MockUpdateTarget updateTarget;
  late MockDeleteTarget deleteTarget;
  late MockSaveTargetDraft saveTargetDraft;

  setUpAll(() {
    registerFallbackValue(
      const TargetDraftParams(
        name: '',
        targetAmount: 0,
        category: TargetCategory.general,
      ),
    );
  });

  setUp(() {
    getTargets = MockGetTargets();
    createTarget = MockCreateTarget();
    updateTarget = MockUpdateTarget();
    deleteTarget = MockDeleteTarget();
    saveTargetDraft = MockSaveTargetDraft();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    SavingsTarget? existingTarget,
    VoidCallback? onClose,
    ValueChanged<String>? onCreated,
    VoidCallback? onUpdated,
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

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<TargetsBloc>.value(
            value: bloc,
            child: NewTargetPage(
              existingTarget: existingTarget,
              onClose: onClose ?? () {},
              onCreated: onCreated ?? (_) {},
              onUpdated: onUpdated,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('validates empty name and supports quick-add, category, priority',
      (tester) async {
    String? createdName;
    when(() => createTarget(any())).thenAnswer(
      (_) async => const Right(
        SavingsTarget(
          id: 't-99',
          name: 'School Fees',
          savedAmount: 0,
          targetAmount: 5500,
          category: TargetCategory.education,
          isPriority: false,
        ),
      ),
    );

    await pumpPage(tester, onCreated: (n) => createdName = n);

    // Empty name triggers validation error.
    final submit = find.text('Create Savings Target');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
    expect(find.text('Enter a target name'), findsOneWidget);
    verifyNever(() => createTarget(any()));

    // Enter name, tap +1,000 quick-add (4,500 -> 5,500), select Education, toggle Priority off.
    await tester.enterText(
      find.byKey(const Key('target_name_field')),
      'School Fees',
    );
    await tester.tap(find.text('+1,000'));
    await tester.pump();
    expect(find.text('5,500'), findsOneWidget);

    await tester.tap(find.text('Education'));
    await tester.pump();

    final toggle = find.byKey(const Key('priority_allocation_switch'));
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pump();

    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(createdName, 'School Fees');
    verify(
      () => createTarget(
        any(
          that: isA<TargetDraftParams>()
              .having((p) => p.name, 'name', 'School Fees')
              .having((p) => p.targetAmount, 'targetAmount', 5500)
              .having((p) => p.category, 'category', TargetCategory.education)
              .having((p) => p.isPriority, 'isPriority', false),
        ),
      ),
    ).called(1);
  });

  testWidgets('saves draft and shows confirmation snackbar', (tester) async {
    when(() => saveTargetDraft(any())).thenAnswer(
      (_) async => const Right(
        SavingsTarget(
          id: 'd-99',
          name: 'Rainy Day',
          savedAmount: 0,
          targetAmount: 4500,
          category: TargetCategory.emergency,
          isDraft: true,
        ),
      ),
    );

    await pumpPage(tester);

    await tester.enterText(
      find.byKey(const Key('target_name_field')),
      'Rainy Day',
    );
    final saveDraft = find.text('Save as Draft & Finish Later');
    await tester.ensureVisible(saveDraft);
    await tester.tap(saveDraft);
    await tester.pumpAndSettle();

    expect(find.text('Draft saved'), findsOneWidget);
    expect(find.text('Drafts (1)'), findsOneWidget);
  });

  testWidgets('renders cleanly on compact 360x640 Android viewport',
      (tester) async {
    await pumpPage(tester, physicalSize: const Size(1080, 1920));

    expect(find.text('New Target'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit mode pre-populates target fields and submits PATCH update',
      (tester) async {
    const existing = SavingsTarget(
      id: 't-7',
      name: 'Old Name',
      savedAmount: 50000,
      targetAmount: 100000,
      category: TargetCategory.education,
      isPriority: false,
    );
    when(() => updateTarget('t-7', any())).thenAnswer(
      (_) async => const Right(
        SavingsTarget(
          id: 't-7',
          name: 'Updated Name',
          savedAmount: 50000,
          targetAmount: 100000,
          category: TargetCategory.education,
          isPriority: false,
        ),
      ),
    );
    when(() => getTargets()).thenAnswer(
      (_) async => const Right(TargetsOverview(targets: [])),
    );

    var updatedCalled = false;
    await pumpPage(
      tester,
      existingTarget: existing,
      onUpdated: () => updatedCalled = true,
    );

    expect(find.text('Edit Target'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Save as Draft & Finish Later'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('target_name_field')),
      'Updated Name',
    );
    final saveBtn = find.text('Save Changes');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(updatedCalled, isTrue);
    verify(
      () => updateTarget(
        't-7',
        any(
          that: isA<TargetDraftParams>()
              .having((p) => p.name, 'name', 'Updated Name')
              .having((p) => p.targetAmount, 'targetAmount', 100000),
        ),
      ),
    ).called(1);
  });
}
