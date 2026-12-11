import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/get_targets.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockTargetsRepository repo;
  late GetTargets usecase;

  const overview = TargetsOverview(targets: []);

  setUp(() {
    repo = MockTargetsRepository();
    usecase = GetTargets(repo);
  });

  test('delegates to TargetsRepository.getTargets', () async {
    when(() => repo.getTargets())
        .thenAnswer((_) async => const Right(overview));

    final result = await usecase();

    expect(result, const Right<Failure, TargetsOverview>(overview));
    verify(() => repo.getTargets()).called(1);
  });
}
