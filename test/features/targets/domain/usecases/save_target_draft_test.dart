import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/usecases/save_target_draft.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockTargetsRepository repo;
  late SaveTargetDraft usecase;

  const draft = SavingsTarget(
    id: 'd-1',
    name: 'Rainy Day',
    savedAmount: 0,
    targetAmount: 4500,
    category: TargetCategory.emergency,
    isDraft: true,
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
    usecase = SaveTargetDraft(repo);
  });

  test('rejects empty draft name', () async {
    final result = await usecase(
      const TargetDraftParams(
        name: '',
        targetAmount: 4500,
        category: TargetCategory.emergency,
      ),
    );

    expect(
      result,
      const Left<Failure, SavingsTarget>(
        ValidationFailure('Enter a target name to save draft'),
      ),
    );
    verifyNever(() => repo.saveDraft(any()));
  });

  test('delegates valid draft to repository', () async {
    when(() => repo.saveDraft(any()))
        .thenAnswer((_) async => const Right(draft));

    final result = await usecase(
      const TargetDraftParams(
        name: ' Rainy Day ',
        targetAmount: 4500,
        category: TargetCategory.emergency,
      ),
    );

    expect(result, const Right<Failure, SavingsTarget>(draft));
    verify(() => repo.saveDraft(any())).called(1);
  });
}
