import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_event.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/home/data/datasources/home_fake_datasource.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/dashboard_summary.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/home_cubit.dart';
import 'package:harvest_haven_mobile/features/targets/data/datasources/targets_fake_datasource.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/bloc/targets_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockGetDashboard getDashboard;

  setUp(() => getDashboard = MockGetDashboard());

  void stub(Either<Failure, DashboardSummary> result) =>
      when(() => getDashboard()).thenAnswer((_) async => result);

  blocTest<HomeCubit, HomeState>(
    'load emits [loading, success] with the summary',
    build: () {
      stub(const Right(sampleDashboard));
      return HomeCubit(getDashboard: getDashboard);
    },
    act: (c) => c.load(),
    expect: () => const [
      HomeState(status: ViewStatus.loading),
      HomeState(status: ViewStatus.success, summary: sampleDashboard),
    ],
  );

  blocTest<HomeCubit, HomeState>(
    'load emits [loading, failure] with the message',
    build: () {
      stub(const Left(ServerFailure('boom')));
      return HomeCubit(getDashboard: getDashboard);
    },
    act: (c) => c.load(),
    expect: () => const [
      HomeState(status: ViewStatus.loading),
      HomeState(status: ViewStatus.failure, message: 'boom'),
    ],
  );

  blocTest<HomeCubit, HomeState>(
    'a failed refresh keeps the old summary',
    build: () {
      stub(const Left(NetworkFailure()));
      return HomeCubit(getDashboard: getDashboard);
    },
    seed: () =>
        const HomeState(status: ViewStatus.success, summary: sampleDashboard),
    act: (c) => c.load(),
    expect: () => const [
      HomeState(status: ViewStatus.loading, summary: sampleDashboard),
      HomeState(
        status: ViewStatus.failure,
        summary: sampleDashboard,
        message: 'No internet connection',
      ),
    ],
  );

  test('withdrawal_created merges authoritative snapshot without full reload', () async {
    final store = MockSecureStore();
    final realtime = RealtimeService(store: store, enabled: false);
    stub(const Right(sampleDashboard));

    final cubit = HomeCubit(getDashboard: getDashboard, realtimeService: realtime);
    await cubit.load();
    verify(() => getDashboard()).called(1);

    realtime.emitEvent(
      const RealtimeEvent(
        type: RealtimeEventType.withdrawalCreated,
        data: {
          'id': '42',
          'amount': 15000,
          'date': '2026-12-17',
          'balance': {
            'total_balance': 85000,
            'this_month': 40000,
            'brought_forward': 45000,
            'deposits': 55000,
            'withdrawals': 15000,
            'received_today': 0,
            'withdrawn_today': 15000,
          },
        },
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(cubit.state.summary?.totalBalance, 85000);
    expect(cubit.state.summary?.withdrawnToday, 15000);
    expect(cubit.state.summary?.withdrawals, 15000);
    expect(cubit.state.summary?.thisMonth, 40000);
    // Complete snapshot merged directly -> no extra getDashboard() reload!
    verifyNever(() => getDashboard());

    await cubit.close();
    await realtime.dispose();
  });

  void expectBalancesUnchanged(
    DashboardSummary? actual,
    DashboardSummary baseline,
  ) {
    expect(actual, isNotNull);
    expect(actual!.totalBalance, baseline.totalBalance);
    expect(actual.changePercent, baseline.changePercent);
    expect(actual.withdrawals, baseline.withdrawals);
    expect(actual.charges, baseline.charges);
    expect(actual.deposits, baseline.deposits);
    expect(actual.lastMonth, baseline.lastMonth);
    expect(actual.thisMonth, baseline.thisMonth);
    expect(actual.receivedToday, baseline.receivedToday);
    expect(actual.withdrawnToday, baseline.withdrawnToday);
  }

  test('deleting the last target clears Home target immediately without changing balances',
      () async {
    final store = MockSecureStore();
    final realtime = RealtimeService(store: store, enabled: false);
    final getTargets = MockGetTargets();
    final createTarget = MockCreateTarget();
    final deleteTarget = MockDeleteTarget();
    final saveDraft = MockSaveTargetDraft();

    const onlyTarget = SavingsTarget(
      id: 't-1',
      name: 'school fee',
      savedAmount: 36000,
      targetAmount: 100000,
      category: TargetCategory.education,
      isPriority: true,
    );

    var dashboardCalls = 0;
    when(() => getDashboard()).thenAnswer((_) async {
      dashboardCalls++;
      if (dashboardCalls == 1) {
        return const Right(sampleDashboard);
      }
      return Right(
        sampleDashboard.copyWith(targetName: '', targetProgress: 0.0),
      );
    });
    when(() => deleteTarget('t-1')).thenAnswer((_) async => const Right(unit));
    when(() => getTargets()).thenAnswer(
      (_) async => const Right(TargetsOverview(targets: [])),
    );

    final homeCubit =
        HomeCubit(getDashboard: getDashboard, realtimeService: realtime);
    final targetsBloc = TargetsBloc(
      getTargets: getTargets,
      createTarget: createTarget,
      saveTargetDraft: saveDraft,
      deleteTarget: deleteTarget,
      realtimeService: realtime,
    );
    await homeCubit.load();
    targetsBloc.emit(
      const TargetsState(
        status: ViewStatus.success,
        overview: TargetsOverview(targets: [onlyTarget]),
      ),
    );

    targetsBloc.add(const TargetDeletedRequested('t-1'));
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(homeCubit.state.summary?.targetName, '');
    expect(homeCubit.state.summary?.targetProgress, 0.0);
    expectBalancesUnchanged(homeCubit.state.summary, sampleDashboard);

    await targetsBloc.close();
    await homeCubit.close();
    await realtime.dispose();
  });

  test('deleting one of many targets switches Home to the next primary target and preserves balances',
      () async {
    final store = MockSecureStore();
    final realtime = RealtimeService(store: store, enabled: false);
    final getTargets = MockGetTargets();
    final createTarget = MockCreateTarget();
    final deleteTarget = MockDeleteTarget();
    final saveDraft = MockSaveTargetDraft();

    const firstTarget = SavingsTarget(
      id: 't-1',
      name: 'school fee',
      savedAmount: 36000,
      targetAmount: 100000,
      category: TargetCategory.education,
      isPriority: true,
    );
    const nextTarget = SavingsTarget(
      id: 't-2',
      name: 'Emergency Fund',
      savedAmount: 72000,
      targetAmount: 100000,
      category: TargetCategory.emergency,
    );

    var dashboardCalls = 0;
    when(() => getDashboard()).thenAnswer((_) async {
      dashboardCalls++;
      if (dashboardCalls == 1) {
        return const Right(sampleDashboard);
      }
      return Right(
        sampleDashboard.copyWith(
          targetName: 'Emergency Fund',
          targetProgress: 0.72,
        ),
      );
    });
    when(() => deleteTarget('t-1')).thenAnswer((_) async => const Right(unit));
    when(() => getTargets()).thenAnswer(
      (_) async => const Right(TargetsOverview(targets: [nextTarget])),
    );

    final homeCubit =
        HomeCubit(getDashboard: getDashboard, realtimeService: realtime);
    final targetsBloc = TargetsBloc(
      getTargets: getTargets,
      createTarget: createTarget,
      saveTargetDraft: saveDraft,
      deleteTarget: deleteTarget,
      realtimeService: realtime,
    );
    await homeCubit.load();
    targetsBloc.emit(
      const TargetsState(
        status: ViewStatus.success,
        overview: TargetsOverview(targets: [firstTarget, nextTarget]),
      ),
    );

    targetsBloc.add(const TargetDeletedRequested('t-1'));
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(homeCubit.state.summary?.targetName, 'Emergency Fund');
    expect(homeCubit.state.summary?.targetProgress, closeTo(0.72, 0.0001));
    expectBalancesUnchanged(homeCubit.state.summary, sampleDashboard);

    await targetsBloc.close();
    await homeCubit.close();
    await realtime.dispose();
  });

  test('deleting when WebSocket is down and dashboard refresh fails still removes deleted target',
      () async {
    final store = MockSecureStore();
    final realtime = RealtimeService(store: store, enabled: false);
    final getTargets = MockGetTargets();
    final createTarget = MockCreateTarget();
    final deleteTarget = MockDeleteTarget();
    final saveDraft = MockSaveTargetDraft();

    const onlyTarget = SavingsTarget(
      id: 't-1',
      name: 'school fee',
      savedAmount: 36000,
      targetAmount: 100000,
      category: TargetCategory.education,
      isPriority: true,
    );

    var dashboardCalls = 0;
    when(() => getDashboard()).thenAnswer((_) async {
      dashboardCalls++;
      if (dashboardCalls == 1) {
        return const Right(sampleDashboard);
      }
      // Phone goes offline right after delete succeeds -> quiet re-check fails.
      return const Left(NetworkFailure());
    });
    when(() => deleteTarget('t-1')).thenAnswer((_) async => const Right(unit));
    when(() => getTargets())
        .thenAnswer((_) async => const Left(NetworkFailure()));

    final homeCubit =
        HomeCubit(getDashboard: getDashboard, realtimeService: realtime);
    final targetsBloc = TargetsBloc(
      getTargets: getTargets,
      createTarget: createTarget,
      saveTargetDraft: saveDraft,
      deleteTarget: deleteTarget,
      realtimeService: realtime,
    );
    await homeCubit.load();
    targetsBloc.emit(
      const TargetsState(
        status: ViewStatus.success,
        overview: TargetsOverview(targets: [onlyTarget]),
      ),
    );

    targetsBloc.add(const TargetDeletedRequested('t-1'));
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(dashboardCalls, 2);
    expect(homeCubit.state.summary?.targetName, '');
    expect(homeCubit.state.summary?.targetProgress, 0.0);
    expectBalancesUnchanged(homeCubit.state.summary, sampleDashboard);

    await targetsBloc.close();
    await homeCubit.close();
    await realtime.dispose();
  });

  test('stale dashboard refresh started before delete cannot bring back deleted target',
      () async {
    final store = MockSecureStore();
    final realtime = RealtimeService(store: store, enabled: false);
    final staleRefresh = Completer<Either<Failure, DashboardSummary>>();
    final freshRefresh = Completer<Either<Failure, DashboardSummary>>();

    var callCount = 0;
    when(() => getDashboard()).thenAnswer((_) {
      callCount++;
      if (callCount == 1) {
        return Future.value(const Right(sampleDashboard));
      }
      if (callCount == 2) {
        // Started BEFORE target deletion, completes AFTER it with stale target.
        return staleRefresh.future;
      }
      // Quiet re-check started AFTER target deletion.
      return freshRefresh.future;
    });

    final homeCubit =
        HomeCubit(getDashboard: getDashboard, realtimeService: realtime);
    await homeCubit.load();

    // Start a dashboard refresh that will hang in flight.
    final inflightLoad = homeCubit.load();
    await Future<void>.delayed(const Duration(milliseconds: 10));

    // Delete happens while the old refresh is still in flight.
    realtime.emitEvent(
      const RealtimeEvent(
        type: RealtimeEventType.targetDeleted,
        data: {
          'id': 't-1',
          'local_sync': true,
          'next_target_name': '',
          'next_target_progress': 0.0,
        },
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(homeCubit.state.summary?.targetName, '');
    expect(homeCubit.state.summary?.targetProgress, 0.0);

    // Old stale refresh finally finishes with the deleted 'school fee' target.
    staleRefresh.complete(const Right(sampleDashboard));
    await inflightLoad;
    await Future<void>.delayed(const Duration(milliseconds: 10));

    // Stale response MUST be ignored -> deleted target does not come back!
    expect(homeCubit.state.summary?.targetName, '');
    expect(homeCubit.state.summary?.targetProgress, 0.0);
    expectBalancesUnchanged(homeCubit.state.summary, sampleDashboard);

    // Even if the newer quiet re-check fails, deleted target stays gone.
    freshRefresh.complete(const Left(NetworkFailure()));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(homeCubit.state.summary?.targetName, '');
    expect(homeCubit.state.summary?.targetProgress, 0.0);

    await homeCubit.close();
    await realtime.dispose();
  });

  test('create and update target update Home dashboard without changing balances',
      () async {
    final store = MockSecureStore();
    final realtime = RealtimeService(store: store, enabled: false);
    final getTargets = MockGetTargets();
    final createTarget = MockCreateTarget();
    final updateTarget = MockUpdateTarget();
    final saveDraft = MockSaveTargetDraft();

    const createParams = TargetDraftParams(
      name: 'Land Fund',
      targetAmount: 500000,
      category: TargetCategory.general,
      isPriority: true,
    );
    const created = SavingsTarget(
      id: 't-new',
      name: 'Land Fund',
      savedAmount: 250000,
      targetAmount: 500000,
      category: TargetCategory.general,
      isPriority: true,
    );
    const updateParams = TargetDraftParams(
      name: 'Land Fund 2027',
      targetAmount: 500000,
      category: TargetCategory.general,
      isPriority: true,
    );
    const updated = SavingsTarget(
      id: 't-new',
      name: 'Land Fund 2027',
      savedAmount: 400000,
      targetAmount: 500000,
      category: TargetCategory.general,
      isPriority: true,
    );

    final emptyDashboard = sampleDashboard.copyWith(
      targetName: '',
      targetProgress: 0.0,
    );
    var dashCalls = 0;
    when(() => getDashboard()).thenAnswer((_) async {
      dashCalls++;
      if (dashCalls == 1) return Right(emptyDashboard);
      return const Left(NetworkFailure());
    });
    when(() => createTarget(createParams))
        .thenAnswer((_) async => const Right(created));
    when(() => updateTarget('t-new', updateParams))
        .thenAnswer((_) async => const Right(updated));
    when(() => getTargets()).thenAnswer(
      (_) async => const Right(TargetsOverview(targets: [updated])),
    );

    final homeCubit =
        HomeCubit(getDashboard: getDashboard, realtimeService: realtime);
    final targetsBloc = TargetsBloc(
      getTargets: getTargets,
      createTarget: createTarget,
      updateTarget: updateTarget,
      saveTargetDraft: saveDraft,
      realtimeService: realtime,
    );
    await homeCubit.load();
    targetsBloc.emit(
      const TargetsState(
        status: ViewStatus.success,
        overview: TargetsOverview(targets: []),
      ),
    );

    targetsBloc.add(const TargetCreatedRequested(createParams));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(homeCubit.state.summary?.targetName, 'Land Fund');
    expect(homeCubit.state.summary?.targetProgress, closeTo(0.5, 0.0001));
    expectBalancesUnchanged(homeCubit.state.summary, emptyDashboard);

    targetsBloc.add(
      const TargetUpdatedRequested(targetId: 't-new', params: updateParams),
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(homeCubit.state.summary?.targetName, 'Land Fund 2027');
    expect(homeCubit.state.summary?.targetProgress, closeTo(0.8, 0.0001));
    expectBalancesUnchanged(homeCubit.state.summary, emptyDashboard);

    await targetsBloc.close();
    await homeCubit.close();
    await realtime.dispose();
  });

  test('failed target delete leaves Home completely unchanged', () async {
    final store = MockSecureStore();
    final realtime = RealtimeService(store: store, enabled: false);
    final getTargets = MockGetTargets();
    final createTarget = MockCreateTarget();
    final deleteTarget = MockDeleteTarget();
    final saveDraft = MockSaveTargetDraft();

    when(() => getDashboard()).thenAnswer((_) async => const Right(sampleDashboard));
    when(() => deleteTarget('t-1'))
        .thenAnswer((_) async => const Left(ServerFailure('Server error')));

    final homeCubit =
        HomeCubit(getDashboard: getDashboard, realtimeService: realtime);
    final targetsBloc = TargetsBloc(
      getTargets: getTargets,
      createTarget: createTarget,
      saveTargetDraft: saveDraft,
      deleteTarget: deleteTarget,
      realtimeService: realtime,
    );
    await homeCubit.load();
    targetsBloc.emit(
      const TargetsState(
        status: ViewStatus.success,
        overview: TargetsOverview(
          targets: [
            SavingsTarget(
              id: 't-1',
              name: 'school fee',
              savedAmount: 36000,
              targetAmount: 100000,
              category: TargetCategory.education,
              isPriority: true,
            ),
          ],
        ),
      ),
    );

    targetsBloc.add(const TargetDeletedRequested('t-1'));
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(homeCubit.state.summary, sampleDashboard);
    verify(() => getDashboard()).called(1);

    await targetsBloc.close();
    await homeCubit.close();
    await realtime.dispose();
  });

  test('fake-API HomeFakeDataSource follows target deletions while keeping balances intact',
      () async {
    final targetsFake = TargetsFakeDataSource(delay: Duration.zero);
    final homeFake = HomeFakeDataSource(
      delay: Duration.zero,
      targetsSource: targetsFake,
    );

    final initial = await homeFake.getDashboard();
    expect(initial.targetName, 'School Fees 2025');
    expect(initial.targetProgress, closeTo(0.8, 0.0001));

    await targetsFake.deleteTarget('t-1');
    final afterFirstDelete = await homeFake.getDashboard();
    expect(afterFirstDelete.targetName, 'Emergency Fund');
    expect(afterFirstDelete.targetProgress, closeTo(0.72, 0.0001));
    expectBalancesUnchanged(afterFirstDelete, initial);

    await targetsFake.deleteTarget('t-2');
    await targetsFake.deleteTarget('t-3');
    final afterAllDeleted = await homeFake.getDashboard();
    expect(afterAllDeleted.targetName, '');
    expect(afterAllDeleted.targetProgress, 0.0);
    expectBalancesUnchanged(afterAllDeleted, initial);
  });
}