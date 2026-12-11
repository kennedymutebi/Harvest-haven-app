import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/transactions/data/models/month_summary_model.dart';
import 'package:harvest_haven_mobile/features/transactions/data/models/transaction_entry_model.dart';
import 'package:harvest_haven_mobile/features/transactions/data/repositories/transactions_repository_impl.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockTransactionsRemoteDataSource remote;
  late TransactionsRepositoryImpl repo;

  const sampleReport = TransactionReportModel(
    unreadNotifications: 3,
    entries: [
      TransactionEntryModel(
        id: '1',
        type: TransactionType.withdrawal,
        title: 'Withdraw',
        subtitle: 'Successfully',
        amount: 3000280,
        dateGroup: 'Today',
      ),
    ],
  );

  const sampleSummaries = [
    MonthSummaryModel(
      id: 'oct-2026',
      periodLabel: 'October',
      asOfDate: '30/11/2026',
      totalCollected: 500000,
      totalWithdrawn: 20000,
      charges: 3000,
      closingBalance: 487000,
    ),
  ];

  setUp(() {
    remote = MockTransactionsRemoteDataSource();
    repo = TransactionsRepositoryImpl(remote: remote);
  });

  test('getTransactions returns report on success', () async {
    when(() => remote.getTransactions()).thenAnswer((_) async => sampleReport);

    final result = await repo.getTransactions();

    expect(result, const Right<Failure, TransactionReport>(sampleReport));
  });

  test('getTransactions maps UnimplementedError to ServerFailure', () async {
    when(() => remote.getTransactions())
        .thenThrow(UnimplementedError('pending transactions endpoint'));

    final result = await repo.getTransactions();

    expect(
      result,
      const Left<Failure, TransactionReport>(
        ServerFailure('pending transactions endpoint'),
      ),
    );
  });

  test('getHistory returns summaries on success', () async {
    when(() => remote.getHistory(HistoryPeriod.monthly))
        .thenAnswer((_) async => sampleSummaries);

    final result = await repo.getHistory(HistoryPeriod.monthly);

    expect(result, const Right<Failure, List<MonthSummary>>(sampleSummaries));
  });

  test('getHistory maps NetworkException to NetworkFailure', () async {
    when(() => remote.getHistory(HistoryPeriod.daily))
        .thenThrow(const NetworkException());

    final result = await repo.getHistory(HistoryPeriod.daily);

    expect(
      result,
      const Left<Failure, List<MonthSummary>>(NetworkFailure()),
    );
  });
}
