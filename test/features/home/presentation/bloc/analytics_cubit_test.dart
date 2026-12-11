import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/home_analytics.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/analytics_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetHomeAnalytics getHomeAnalytics;

  const sampleAnalytics = HomeAnalytics(
    totalSavingThisMonth: 5300000,
    balance: 1000,
    selectedMonth: 'Apr',
    unreadNotifications: 3,
    balanceSeries: [
      MonthlyBalancePoint(month: 'Jan', low: 25, mid: 45, high: 65),
      MonthlyBalancePoint(month: 'Apr', low: 22, mid: 45, high: 72),
    ],
    monthlySavings: [
      MonthlySavingPoint(month: 'JAN', amount: 370),
      MonthlySavingPoint(month: 'APR', amount: 305),
    ],
  );

  setUp(() => getHomeAnalytics = MockGetHomeAnalytics());

  void stub(Either<Failure, HomeAnalytics> result) =>
      when(() => getHomeAnalytics()).thenAnswer((_) async => result);

  blocTest<AnalyticsCubit, AnalyticsState>(
    'load emits [loading, success] with analytics and default selectedMonth',
    build: () {
      stub(const Right(sampleAnalytics));
      return AnalyticsCubit(getHomeAnalytics: getHomeAnalytics);
    },
    act: (c) => c.load(),
    expect: () => const [
      AnalyticsState(status: ViewStatus.loading),
      AnalyticsState(
        status: ViewStatus.success,
        analytics: sampleAnalytics,
        selectedMonth: 'Apr',
      ),
    ],
  );

  blocTest<AnalyticsCubit, AnalyticsState>(
    'load emits [loading, failure] on error',
    build: () {
      stub(const Left(ServerFailure('Analytics endpoint unavailable')));
      return AnalyticsCubit(getHomeAnalytics: getHomeAnalytics);
    },
    act: (c) => c.load(),
    expect: () => const [
      AnalyticsState(status: ViewStatus.loading),
      AnalyticsState(
        status: ViewStatus.failure,
        message: 'Analytics endpoint unavailable',
      ),
    ],
  );

  blocTest<AnalyticsCubit, AnalyticsState>(
    'a failed refresh preserves cached analytics',
    build: () {
      stub(const Left(NetworkFailure()));
      return AnalyticsCubit(getHomeAnalytics: getHomeAnalytics);
    },
    seed: () => const AnalyticsState(
      status: ViewStatus.success,
      analytics: sampleAnalytics,
      selectedMonth: 'Apr',
    ),
    act: (c) => c.load(),
    expect: () => const [
      AnalyticsState(
        status: ViewStatus.loading,
        analytics: sampleAnalytics,
        selectedMonth: 'Apr',
      ),
      AnalyticsState(
        status: ViewStatus.failure,
        analytics: sampleAnalytics,
        selectedMonth: 'Apr',
        message: 'No internet connection',
      ),
    ],
  );

  blocTest<AnalyticsCubit, AnalyticsState>(
    'toggleMonthDropdown and selectMonth update selection cleanly',
    build: () => AnalyticsCubit(getHomeAnalytics: getHomeAnalytics),
    seed: () => const AnalyticsState(
      status: ViewStatus.success,
      analytics: sampleAnalytics,
      selectedMonth: 'Apr',
    ),
    act: (c) {
      c.toggleMonthDropdown();
      c.selectMonth('Jan');
    },
    expect: () => const [
      AnalyticsState(
        status: ViewStatus.success,
        analytics: sampleAnalytics,
        selectedMonth: 'Apr',
        monthDropdownOpen: true,
      ),
      AnalyticsState(
        status: ViewStatus.success,
        analytics: sampleAnalytics,
        selectedMonth: 'Jan',
        monthDropdownOpen: false,
      ),
    ],
  );
}
