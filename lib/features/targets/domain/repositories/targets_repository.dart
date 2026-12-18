import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';

abstract class TargetsRepository {
  Future<Either<Failure, TargetsOverview>> getTargets();
  Future<Either<Failure, SavingsTarget>> createTarget(TargetDraftParams params);
  Future<Either<Failure, SavingsTarget>> updateTarget(
    String targetId,
    TargetDraftParams params,
  );
  Future<Either<Failure, Unit>> deleteTarget(String targetId);
  Future<Either<Failure, SavingsTarget>> saveDraft(TargetDraftParams params);
}
