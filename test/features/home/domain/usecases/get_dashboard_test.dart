import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/home/domain/entities/dashboard_summary.dart';
import 'package:harvest_haven_mobile/features/home/domain/usecases/get_dashboard.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockHomeRepository repo;
  late GetDashboard useCase;

  setUp(() {
    repo = MockHomeRepository();
    useCase = GetDashboard(repo);
  });

  test('returns the summary from the repository', () async {
    when(() => repo.getDashboard()).thenAnswer((_) async =>
        const Right<Failure, DashboardSummary>(sampleDashboard));

    final result = await useCase();

    expect(result,
        const Right<Failure, DashboardSummary>(sampleDashboard));
  });

  test('passes failures through', () async {
    when(() => repo.getDashboard()).thenAnswer((_) async =>
        const Left<Failure, DashboardSummary>(NetworkFailure()));

    final result = await useCase();

    expect(result, const Left<Failure, DashboardSummary>(NetworkFailure()));
  });
}