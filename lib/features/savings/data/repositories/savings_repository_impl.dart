import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/error/guard.dart';
import 'package:harvest_haven_mobile/features/savings/data/datasources/savings_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';
import 'package:harvest_haven_mobile/features/savings/domain/repositories/savings_repository.dart';

class SavingsRepositoryImpl implements SavingsRepository {
  SavingsRepositoryImpl({required SavingsRemoteDataSource remote})
      : _remote = remote;

  final SavingsRemoteDataSource _remote;

  @override
  Future<Either<Failure, SavingsLedger>> getSavings() =>
      _guarded(() => _remote.getSavings());

  @override
  Future<Either<Failure, SavingsLedger>> getWithdrawals() =>
      _guarded(() => _remote.getWithdrawals());

  Future<Either<Failure, SavingsLedger>> _guarded(
    Future<SavingsLedger> Function() call,
  ) async {
    try {
      return await guardCall<SavingsLedger>(call);
    } on UnimplementedError catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Savings API endpoint is not yet configured.',
        ),
      );
    }
  }
}
