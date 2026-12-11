import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/usecases/get_transactions.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockTransactionsRepository repo;
  late GetTransactions usecase;

  const sampleReport = TransactionReport(entries: []);

  setUp(() {
    repo = MockTransactionsRepository();
    usecase = GetTransactions(repo);
  });

  test('delegates to TransactionsRepository.getTransactions', () async {
    when(() => repo.getTransactions())
        .thenAnswer((_) async => const Right(sampleReport));

    final result = await usecase();

    expect(result, const Right<Failure, TransactionReport>(sampleReport));
    verify(() => repo.getTransactions()).called(1);
  });
}
