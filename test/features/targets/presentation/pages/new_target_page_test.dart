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
    saveTargetDraft = MockSaveTargetDraft();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    VoidCallback? onClose,
    ValueChanged<String>? onCreated,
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

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<TargetsBloc>.value(
            value: bloc,
            child: NewTargetPage(
              onClose: onClose ?? () {},
              onCreated: onCreated ?? (_) {},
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
}
