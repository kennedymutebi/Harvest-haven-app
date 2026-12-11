import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:harvest_haven_mobile/features/settings/domain/repositories/settings_repository.dart';

class UpdateAvatar {
  UpdateAvatar(this._repository);
  final SettingsRepository _repository;

  Future<Either<Failure, Profile>> call(String avatarId) async {
    final error = Validators.required(avatarId, 'Select an avatar');
    if (error != null) return Left(ValidationFailure(error));
    return _repository.updateAvatar(avatarId.trim());
  }
}
