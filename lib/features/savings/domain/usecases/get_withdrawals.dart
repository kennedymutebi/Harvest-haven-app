import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';
import 'package:harvest_haven_mobile/features/savings/domain/repositories/savings_repository.dart';

class GetWithdrawals {
  GetWithdrawals(this._repository);
  final SavingsRepository _repository;

  Future<Either<Failure, SavingsLedger>> call({DateTime? from, DateTime? to}) =>
      _repository.getWithdrawals(from: from, to: to);
}
