import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/error/guard.dart';
import 'package:harvest_haven_mobile/features/transactions/data/datasources/transactions_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/repositories/transactions_repository.dart';

class TransactionsRepositoryImpl implements TransactionsRepository {
  TransactionsRepositoryImpl({required TransactionsRemoteDataSource remote})
      : _remote = remote;

  final TransactionsRemoteDataSource _remote;

  @override
  Future<Either<Failure, TransactionReport>> getTransactions({
    DateTime? from,
    DateTime? to,
  }) =>
      _guarded(() => _remote.getTransactions(from: from, to: to));

  @override
  Future<Either<Failure, List<MonthSummary>>> getHistory(
    HistoryPeriod period,
  ) =>
      _guarded(() => _remote.getHistory(period));

  Future<Either<Failure, T>> _guarded<T>(Future<T> Function() call) async {
    try {
      return await guardCall<T>(call);
    } on UnimplementedError catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Transactions API endpoint is not yet configured.',
        ),
      );
    }
  }
}
