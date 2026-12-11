import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/create_target.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockTargetsRepository repo;
  late CreateTarget usecase;

  const created = SavingsTarget(
    id: 't-1',
    name: 'School Fees',
    savedAmount: 0,
    targetAmount: 5000,
    category: TargetCategory.education,
  );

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
    repo = MockTargetsRepository();
    usecase = CreateTarget(repo);
  });

  test('rejects empty name without calling repository', () async {
    final result = await usecase(
      const TargetDraftParams(
        name: '   ',
        targetAmount: 5000,
        category: TargetCategory.education,
      ),
    );

    expect(
      result,
      const Left<Failure, SavingsTarget>(
        ValidationFailure('Enter a target name'),
      ),
    );
    verifyNever(() => repo.createTarget(any()));
  });

  test('rejects zero or negative amount without calling repository', () async {
    final result = await usecase(
      const TargetDraftParams(
        name: 'School Fees',
        targetAmount: 0,
        category: TargetCategory.education,
      ),
    );

    expect(
      result,
      const Left<Failure, SavingsTarget>(
        ValidationFailure('Enter a target amount greater than UGX 0'),
      ),
    );
    verifyNever(() => repo.createTarget(any()));
  });

  test('trims name and delegates to repository when valid', () async {
    when(() => repo.createTarget(any()))
        .thenAnswer((_) async => const Right(created));

    final result = await usecase(
      const TargetDraftParams(
        name: '  School Fees  ',
        targetAmount: 5000,
        category: TargetCategory.education,
      ),
    );

    expect(result, const Right<Failure, SavingsTarget>(created));
    verify(
      () => repo.createTarget(
        const TargetDraftParams(
          name: 'School Fees',
          targetAmount: 5000,
          category: TargetCategory.education,
        ),
      ),
    ).called(1);
  });
}
