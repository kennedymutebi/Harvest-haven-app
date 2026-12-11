import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';

abstract class SavingsRepository {
  Future<Either<Failure, SavingsLedger>> getSavings();
  Future<Either<Failure, SavingsLedger>> getWithdrawals();
}
