import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';

abstract class SettingsRepository {
  Future<Either<Failure, Profile>> getProfile();
  Future<Either<Failure, Profile>> updateAvatar(String avatarId);
  Future<Either<Failure, Profile>> uploadProfilePhoto({
    required List<int> bytes,
    required String filename,
  });
  Future<Either<Failure, Profile>> updateLanguage(String language);
  Future<Either<Failure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
