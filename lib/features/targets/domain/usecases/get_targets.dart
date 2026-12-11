import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/repositories/targets_repository.dart';

class GetTargets {
  GetTargets(this._repository);
  final TargetsRepository _repository;

  Future<Either<Failure, TargetsOverview>> call() => _repository.getTargets();
}
