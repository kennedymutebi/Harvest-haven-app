import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_event.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/bloc/targets_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetTargets getTargets;
  late MockCreateTarget createTarget;
  late MockUpdateTarget updateTarget;
  late MockDeleteTarget deleteTarget;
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
    updateTarget = MockUpdateTarget();
    deleteTarget = MockDeleteTarget();
    saveTargetDraft = MockSaveTargetDraft();
  });

  TargetsBloc buildBloc() => TargetsBloc(
        getTargets: getTargets,
        createTarget: createTarget,
        updateTarget: updateTarget,
        deleteTarget: deleteTarget,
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

  blocTest<TargetsBloc, TargetsState>(
    'TargetUpdatedRequested updates target and refreshes deterministic overview',
    build: () {
      const updated = SavingsTarget(
        id: 't-1',
        name: 'School Fees Revised',
        savedAmount: 3500,
        targetAmount: 4000,
        category: TargetCategory.education,
        isPriority: true,
      );
      when(() => updateTarget('t-1', draftParams))
          .thenAnswer((_) async => const Right(updated));
      when(() => getTargets()).thenAnswer(
        (_) async => const Right(TargetsOverview(targets: [updated, target2])),
      );
      return buildBloc();
    },
    seed: () => const TargetsState(
      status: ViewStatus.success,
      overview: overview,
    ),
    act: (b) => b.add(
      const TargetUpdatedRequested(targetId: 't-1', params: draftParams),
    ),
    verify: (b) {
      expect(b.state.submitStatus, ViewStatus.success);
      expect(b.state.lastAction, TargetSubmissionAction.updated);
      expect(b.state.overview?.targets.first.name, 'School Fees Revised');
    },
  );

  blocTest<TargetsBloc, TargetsState>(
    'TargetDeletedRequested removes target and emits deleted action',
    build: () {
      when(() => deleteTarget('t-1'))
          .thenAnswer((_) async => const Right(unit));
      when(() => getTargets()).thenAnswer(
        (_) async => const Right(TargetsOverview(targets: [target2])),
      );
      return buildBloc();
    },
    seed: () => const TargetsState(
      status: ViewStatus.success,
      overview: overview,
    ),
    act: (b) => b.add(const TargetDeletedRequested('t-1')),
    verify: (b) {
      expect(b.state.submitStatus, ViewStatus.success);
      expect(b.state.lastAction, TargetSubmissionAction.deleted);
      expect(b.state.overview?.targets, const [target2]);
    },
  );

  test('selectPrimaryTarget matches backend priority-oldest rule and skips drafts',
      () {
    const draftPriority = SavingsTarget(
      id: 'd-1',
      name: 'Draft Priority',
      savedAmount: 0,
      targetAmount: 1000,
      category: TargetCategory.general,
      isPriority: true,
      isDraft: true,
    );
    const olderPriority = SavingsTarget(
      id: 't-10',
      name: 'Older Priority',
      savedAmount: 1000,
      targetAmount: 2000,
      category: TargetCategory.education,
      isPriority: true,
    );
    const newerPriority = SavingsTarget(
      id: 't-11',
      name: 'Newer Priority',
      savedAmount: 500,
      targetAmount: 2000,
      category: TargetCategory.general,
      isPriority: true,
    );

    expect(
      TargetsBloc.selectPrimaryTarget(
        const [draftPriority, target1, olderPriority, newerPriority],
      ),
      olderPriority,
    );
    expect(
      TargetsBloc.selectPrimaryTarget(const [draftPriority, target1, target2]),
      target1,
    );
    expect(TargetsBloc.selectPrimaryTarget(const [draftPriority]), isNull);
  });

  test('emits local targetDeleted for both active archive and draft delete, and skips emit on failure',
      () async {
    final store = MockSecureStore();
    final realtime = RealtimeService(store: store, enabled: false);
    final emitted = <RealtimeEvent>[];
    final sub = realtime.events.listen(emitted.add);

    const draft = SavingsTarget(
      id: 'd-1',
      name: 'Draft Goal',
      savedAmount: 0,
      targetAmount: 5000,
      category: TargetCategory.general,
      isDraft: true,
    );

    when(() => deleteTarget('d-1')).thenAnswer((_) async => const Right(unit));
    when(() => deleteTarget('t-1')).thenAnswer((_) async => const Right(unit));
    when(() => deleteTarget('t-2'))
        .thenAnswer((_) async => const Left(ServerFailure('delete failed')));

    var getTargetsCall = 0;
    when(() => getTargets()).thenAnswer((_) async {
      getTargetsCall++;
      if (getTargetsCall == 1) {
        // After draft delete: active targets unchanged.
        return const Right(TargetsOverview(targets: [target1, target2]));
      }
      // After active target archive: target2 becomes primary.
      return const Right(TargetsOverview(targets: [target2]));
    });

    final bloc = TargetsBloc(
      getTargets: getTargets,
      createTarget: createTarget,
      updateTarget: updateTarget,
      deleteTarget: deleteTarget,
      saveTargetDraft: saveTargetDraft,
      realtimeService: realtime,
    );
    bloc.emit(
      const TargetsState(
        status: ViewStatus.success,
        overview: TargetsOverview(targets: [target1, target2], drafts: [draft]),
      ),
    );

    // 1. Draft delete succeeds -> emits targetDeleted preserving active primary target1.
    bloc.add(const TargetDeletedRequested('d-1'));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(emitted.length, 1);
    expect(emitted.last.type, RealtimeEventType.targetDeleted);
    expect(emitted.last.data['id'], 'd-1');
    expect(emitted.last.data['next_target_name'], 'School Fees');

    // 2. Active target archive succeeds -> emits targetDeleted with next primary target2.
    bloc.add(const TargetDeletedRequested('t-1'));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(emitted.length, 2);
    expect(emitted.last.type, RealtimeEventType.targetDeleted);
    expect(emitted.last.data['id'], 't-1');
    expect(emitted.last.data['next_target_name'], 'Laptop');
    expect(emitted.last.data['next_target_progress'], 1.0);

    // 3. Delete fails on server -> NO event emitted!
    bloc.add(const TargetDeletedRequested('t-2'));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(emitted.length, 2);

    await sub.cancel();
    await bloc.close();
    await realtime.dispose();
  });

  test('does not emit local create or update event when server request fails',
      () async {
    final store = MockSecureStore();
    final realtime = RealtimeService(store: store, enabled: false);
    final emitted = <RealtimeEvent>[];
    final sub = realtime.events.listen(emitted.add);

    when(() => createTarget(draftParams))
        .thenAnswer((_) async => const Left(ServerFailure('create failed')));
    when(() => updateTarget('t-1', draftParams))
        .thenAnswer((_) async => const Left(ServerFailure('update failed')));

    final bloc = TargetsBloc(
      getTargets: getTargets,
      createTarget: createTarget,
      updateTarget: updateTarget,
      deleteTarget: deleteTarget,
      saveTargetDraft: saveTargetDraft,
      realtimeService: realtime,
    );
    bloc.emit(
      const TargetsState(status: ViewStatus.success, overview: overview),
    );

    bloc.add(const TargetCreatedRequested(draftParams));
    bloc.add(const TargetUpdatedRequested(targetId: 't-1', params: draftParams));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(emitted, isEmpty);

    await sub.cancel();
    await bloc.close();
    await realtime.dispose();
  });
}
