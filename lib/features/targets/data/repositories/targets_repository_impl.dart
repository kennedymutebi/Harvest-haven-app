import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/error/guard.dart';
import 'package:harvest_haven_mobile/features/targets/data/datasources/targets_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/repositories/targets_repository.dart';

class TargetsRepositoryImpl implements TargetsRepository {
  TargetsRepositoryImpl({required TargetsRemoteDataSource remote})
      : _remote = remote;

  final TargetsRemoteDataSource _remote;

  @override
  Future<Either<Failure, TargetsOverview>> getTargets() =>
      _guarded(() => _remote.getTargets());

  @override
  Future<Either<Failure, SavingsTarget>> createTarget(
    TargetDraftParams params,
  ) =>
      _guarded(() => _remote.createTarget(params));

  @override
  Future<Either<Failure, SavingsTarget>> updateTarget(
    String targetId,
    TargetDraftParams params,
  ) =>
      _guarded(() => _remote.updateTarget(targetId, params));

  @override
  Future<Either<Failure, Unit>> deleteTarget(String targetId) =>
      _guarded(() async {
        await _remote.deleteTarget(targetId);
        return unit;
      });

  @override
  Future<Either<Failure, SavingsTarget>> saveDraft(TargetDraftParams params) =>
      _guarded(() => _remote.saveDraft(params));

  Future<Either<Failure, T>> _guarded<T>(Future<T> Function() call) async {
    try {
      return await guardCall<T>(call);
    } on UnimplementedError catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Savings targets API endpoint is not yet configured.',
        ),
      );
    }
  }
}
