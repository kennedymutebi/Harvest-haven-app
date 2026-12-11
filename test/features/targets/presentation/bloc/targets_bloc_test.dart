import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/bloc/targets_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetTargets getTargets;
  late MockCreateTarget createTarget;
  late MockSaveTargetDraft saveTargetDraft;

  const target1 = SavingsTarget(
    id: 't-1',
    name: 'School Fees',
    savedAmount: 2800,
    targetAmount: 3500,
    category: TargetCategory.education,
  );
  const target2 = SavingsTarget(
    id: 't-2',
    name: 'Laptop',
    savedAmount: 5000,
    targetAmount: 5000,
    category: TargetCategory.general,
  );
  const overview = TargetsOverview(targets: [target1, target2]);

  const draftParams = TargetDraftParams(
    name: 'Rainy Day',
    targetAmount: 4500,
    category: TargetCategory.emergency,
    isPriority: true,
  );
  const createdTarget = SavingsTarget(
    id: 't-3',
    name: 'Rainy Day',
    savedAmount: 0,
    targetAmount: 4500,
    category: TargetCategory.emergency,
    isPriority: true,
  );

  setUp(() {
    getTargets = MockGetTargets();
    createTarget = MockCreateTarget();
    saveTargetDraft = MockSaveTargetDraft();
  });

  TargetsBloc buildBloc() => TargetsBloc(
        getTargets: getTargets,
        createTarget: createTarget,
        saveTargetDraft: saveTargetDraft,
      );

  blocTest<TargetsBloc, TargetsState>(
    'TargetsRequested emits [loading, success] with overview',
    build: () {
      when(() => getTargets()).thenAnswer((_) async => const Right(overview));
      return buildBloc();
    },
    act: (b) => b.add(const TargetsRequested()),
    expect: () => const [
      TargetsState(status: ViewStatus.loading),
      TargetsState(status: ViewStatus.success, overview: overview),
    ],
  );

  blocTest<TargetsBloc, TargetsState>(
    'TargetFilterChanged filters completed targets accurately',
    build: buildBloc,
    seed: () => const TargetsState(
      status: ViewStatus.success,
      overview: overview,
    ),
    act: (b) => b.add(const TargetFilterChanged(TargetFilter.completed)),
    verify: (b) {
      expect(b.state.filteredTargets, const [target2]);
    },
  );

  blocTest<TargetsBloc, TargetsState>(
    'TargetCreatedRequested prepends priority target and emits created action',
    build: () {
      when(() => createTarget(draftParams))
          .thenAnswer((_) async => const Right(createdTarget));
      return buildBloc();
    },
    seed: () => const TargetsState(
      status: ViewStatus.success,
      overview: overview,
    ),
    act: (b) => b.add(const TargetCreatedRequested(draftParams)),
    expect: () => const [
      TargetsState(
        status: ViewStatus.success,
        overview: overview,
        submitStatus: ViewStatus.loading,
      ),
      TargetsState(
        status: ViewStatus.success,
        overview: TargetsOverview(targets: [createdTarget, target1, target2]),
        submitStatus: ViewStatus.success,
        lastAction: TargetSubmissionAction.created,
        lastSubmittedTarget: createdTarget,
      ),
    ],
  );

  blocTest<TargetsBloc, TargetsState>(
    'TargetDraftSavedRequested appends draft and emits draftSaved notice',
    build: () {
      when(() => saveTargetDraft(draftParams))
          .thenAnswer((_) async => const Right(createdTarget));
      return buildBloc();
    },
    seed: () => const TargetsState(
      status: ViewStatus.success,
      overview: overview,
    ),
    act: (b) => b.add(const TargetDraftSavedRequested(draftParams)),
    expect: () => const [
      TargetsState(
        status: ViewStatus.success,
        overview: overview,
        submitStatus: ViewStatus.loading,
      ),
      TargetsState(
        status: ViewStatus.success,
        overview: TargetsOverview(
          targets: [target1, target2],
          drafts: [createdTarget],
        ),
        submitStatus: ViewStatus.success,
        lastAction: TargetSubmissionAction.draftSaved,
        lastSubmittedTarget: createdTarget,
        message: 'Draft saved',
      ),
    ],
  );

  blocTest<TargetsBloc, TargetsState>(
    'TargetCreatedRequested emits failure on error',
    build: () {
      when(() => createTarget(draftParams))
          .thenAnswer((_) async => const Left(NetworkFailure()));
      return buildBloc();
    },
    act: (b) => b.add(const TargetCreatedRequested(draftParams)),
    expect: () => const [
      TargetsState(submitStatus: ViewStatus.loading),
      TargetsState(
        submitStatus: ViewStatus.failure,
        message: 'No internet connection',
      ),
    ],
  );
}
