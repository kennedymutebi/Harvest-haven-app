import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/repositories/targets_repository.dart';

class UpdateTarget {
  UpdateTarget(this._repo);

  final TargetsRepository _repo;

  Future<Either<Failure, SavingsTarget>> call(
    String targetId,
    TargetDraftParams params,
  ) =>
      _repo.updateTarget(targetId, params);
}
