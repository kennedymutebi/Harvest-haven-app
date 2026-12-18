import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/targets/domain/repositories/targets_repository.dart';

class DeleteTarget {
  DeleteTarget(this._repo);

  final TargetsRepository _repo;

  Future<Either<Failure, Unit>> call(String targetId) =>
      _repo.deleteTarget(targetId);
}
