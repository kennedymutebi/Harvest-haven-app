import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/repositories/transactions_repository.dart';

class GetHistory {
  GetHistory(this._repository);
  final TransactionsRepository _repository;

  Future<Either<Failure, List<MonthSummary>>> call(HistoryPeriod period) =>
      _repository.getHistory(period);
}
