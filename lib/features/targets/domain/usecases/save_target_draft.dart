import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/domain/repositories/targets_repository.dart';

class SaveTargetDraft {
  SaveTargetDraft(this._repository);
  final TargetsRepository _repository;

  Future<Either<Failure, SavingsTarget>> call(TargetDraftParams params) async {
    final nameError =
        Validators.required(params.name, 'Enter a target name to save draft');
    if (nameError != null) return Left(ValidationFailure(nameError));

    return _repository.saveDraft(
      TargetDraftParams(
        name: params.name.trim(),
        targetAmount: params.targetAmount < 0 ? 0 : params.targetAmount,
        category: params.category,
        targetDate: params.targetDate,
        isPriority: params.isPriority,
      ),
    );
  }
}
