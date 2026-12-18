import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';

abstract class TransactionsRepository {
  Future<Either<Failure, TransactionReport>> getTransactions({
    DateTime? from,
    DateTime? to,
  });
  Future<Either<Failure, List<MonthSummary>>> getHistory(HistoryPeriod period);
}
