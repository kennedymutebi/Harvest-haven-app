import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/dashboard_summary.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/home_cubit.dart';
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
}