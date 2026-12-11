import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/features/settings/domain/repositories/settings_repository.dart';

/// Authenticated in-app password change use case (`Group 12350.png`).
/// Distinct from the unauthenticated forgot-password reset-token flow.
class ChangeAccountPassword {
  ChangeAccountPassword(this._repository);
  final SettingsRepository _repository;

  static const minPasswordLength = 6;

  Future<Either<Failure, Unit>> call({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final error =
        Validators.required(currentPassword, 'Enter your recent password') ??
            Validators.required(newPassword, 'Enter a new password') ??
            Validators.minLength(
              newPassword,
              minPasswordLength,
              'Password must be at least $minPasswordLength characters',
            ) ??
            Validators.matches(
              confirmPassword,
              newPassword,
              'Passwords do not match',
            );
    if (error != null) return Left(ValidationFailure(error));

    return _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }
}
