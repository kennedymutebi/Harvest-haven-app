import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:harvest_haven_mobile/features/settings/domain/repositories/settings_repository.dart';

class UploadProfilePhoto {
  UploadProfilePhoto(this._repo);

  final SettingsRepository _repo;

  Future<Either<Failure, Profile>> call({
    required List<int> bytes,
    required String filename,
  }) =>
      _repo.uploadProfilePhoto(bytes: bytes, filename: filename);
}
