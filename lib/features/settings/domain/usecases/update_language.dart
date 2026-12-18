import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:harvest_haven_mobile/features/settings/domain/repositories/settings_repository.dart';

class UpdateLanguage {
  UpdateLanguage(this._repository);
  final SettingsRepository _repository;

  Future<Either<Failure, Profile>> call(String language) =>
      _repository.updateLanguage(language);
}
