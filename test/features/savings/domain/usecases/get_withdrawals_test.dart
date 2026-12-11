import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';
import 'package:harvest_haven_mobile/features/savings/domain/usecases/get_withdrawals.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSavingsRepository repo;
  late GetWithdrawals usecase;

  final sampleLedger = SavingsLedger(
    totalAmount: 20350000,
    entries: [SavingEntry(id: '1', date: DateTime(2026, 10, 4), amount: 500000)],
  );

  setUp(() {
    repo = MockSavingsRepository();
    usecase = GetWithdrawals(repo);
  });

  test('delegates to SavingsRepository.getWithdrawals', () async {
    when(() => repo.getWithdrawals())
        .thenAnswer((_) async => Right(sampleLedger));

    final result = await usecase();

    expect(result, Right<Failure, SavingsLedger>(sampleLedger));
    verify(() => repo.getWithdrawals()).called(1);
  });
}
