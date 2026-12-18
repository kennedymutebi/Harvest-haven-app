import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/repositories/transactions_repository.dart';

class GetTransactions {
  GetTransactions(this._repository);
  final TransactionsRepository _repository;

  Future<Either<Failure, TransactionReport>> call({
    DateTime? from,
    DateTime? to,
  }) =>
      _repository.getTransactions(from: from, to: to);
}
