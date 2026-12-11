import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/usecases/get_history.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockTransactionsRepository repo;
  late GetHistory usecase;

  setUp(() {
    repo = MockTransactionsRepository();
    usecase = GetHistory(repo);
  });

  test('delegates to TransactionsRepository.getHistory with selected period',
      () async {
    when(() => repo.getHistory(HistoryPeriod.annual))
        .thenAnswer((_) async => const Right(<MonthSummary>[]));

    final result = await usecase(HistoryPeriod.annual);

    expect(result, const Right<Failure, List<MonthSummary>>(<MonthSummary>[]));
    verify(() => repo.getHistory(HistoryPeriod.annual)).called(1);
  });
}
