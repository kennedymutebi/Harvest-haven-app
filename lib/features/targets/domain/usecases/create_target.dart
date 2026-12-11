import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/repositories/targets_repository.dart';

class CreateTarget {
  CreateTarget(this._repository);
  final TargetsRepository _repository;

  Future<Either<Failure, SavingsTarget>> call(TargetDraftParams params) async {
    final nameError =
        Validators.required(params.name, 'Enter a target name');
    if (nameError != null) return Left(ValidationFailure(nameError));

    if (params.targetAmount <= 0) {
      return const Left(
        ValidationFailure('Enter a target amount greater than UGX 0'),
      );
    }

    return _repository.createTarget(
      TargetDraftParams(
        name: params.name.trim(),
        targetAmount: params.targetAmount,
        category: params.category,
        targetDate: params.targetDate,
        isPriority: params.isPriority,
      ),
    );
  }
}
