import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/error/guard.dart';
import 'package:harvest_haven_mobile/features/settings/data/datasources/settings_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:harvest_haven_mobile/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({required SettingsRemoteDataSource remote})
      : _remote = remote;

  final SettingsRemoteDataSource _remote;

  @override
  Future<Either<Failure, Profile>> getProfile() =>
      _guarded(() => _remote.getProfile());

  @override
  Future<Either<Failure, Profile>> updateAvatar(String avatarId) =>
      _guarded(() => _remote.updateAvatar(avatarId));

  @override
  Future<Either<Failure, Profile>> uploadProfilePhoto({
    required List<int> bytes,
    required String filename,
  }) =>
      _guarded(
        () => _remote.uploadProfilePhoto(bytes: bytes, filename: filename),
      );

  @override
  Future<Either<Failure, Profile>> updateLanguage(String language) =>
      _guarded(() => _remote.updateLanguage(language));

  @override
  Future<Either<Failure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _guarded<Unit>(() async {
        await _remote.changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
        );
        return unit;
      });

  Future<Either<Failure, T>> _guarded<T>(Future<T> Function() call) async {
    try {
      return await guardCall<T>(call);
    } on UnimplementedError catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Settings API endpoint is not yet configured.',
        ),
      );
    }
  }
}
