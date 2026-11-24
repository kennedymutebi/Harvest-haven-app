import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/features/auth/domain/repositories/auth_repository.dart';

class ChangePassword {
  ChangePassword(this._repository);
  final AuthRepository _repository;

  static const minPasswordLength = 6;

  Future<Either<Failure, Unit>> call({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final error = Validators.required(newPassword, 'Enter a new password') ??
        Validators.minLength(newPassword, minPasswordLength,
            'Password must be at least $minPasswordLength characters') ??
        Validators.matches(
            confirmPassword, newPassword, 'Passwords do not match');
    if (error != null) return Left(ValidationFailure(error));

    return _repository.changePassword(
        resetToken: resetToken, newPassword: newPassword);
  }
}