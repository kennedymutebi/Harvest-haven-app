import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';
import 'package:harvest_haven_mobile/features/savings/domain/usecases/get_savings.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSavingsRepository repo;
  late GetSavings usecase;

  final sampleLedger = SavingsLedger(
    totalAmount: 3200000,
    entries: [SavingEntry(id: '1', date: DateTime(2026, 10, 4), amount: 500000)],
  );

  setUp(() {
    repo = MockSavingsRepository();
    usecase = GetSavings(repo);
  });

  test('delegates to SavingsRepository.getSavings', () async {
    when(() => repo.getSavings()).thenAnswer((_) async => Right(sampleLedger));

    final result = await usecase();

    expect(result, Right<Failure, SavingsLedger>(sampleLedger));
    verify(() => repo.getSavings()).called(1);
  });
}
