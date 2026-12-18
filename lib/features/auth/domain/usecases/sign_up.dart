import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';
import 'package:harvest_haven_mobile/features/auth/domain/repositories/auth_repository.dart';

class SignUp {
  SignUp(this._repository);
  final AuthRepository _repository;

  static const minPasswordLength = 6;

  Future<Either<Failure, User>> call({
    required String username,
    required String userId,
    required String code,
    required String password,
    required String confirmPassword,
    required bool acceptedTerms,
  }) async {
    final error =
        Validators.required(username, 'Enter the username given by admin') ??
            Validators.required(userId, 'Enter the user ID given by admin') ??
            Validators.required(
                code, 'Enter the activation code given by admin') ??
            Validators.required(password, 'Enter a password') ??
            Validators.minLength(password, minPasswordLength,
                'Password must be at least $minPasswordLength characters') ??
            Validators.matches(
                confirmPassword, password, 'Passwords do not match') ??
            (acceptedTerms
                ? null
                : 'Accept the Terms and Conditions to continue');

    if (error != null) return Left(ValidationFailure(error));

    return _repository.signUp(
      username: username.trim(),
      userId: userId.trim(),
      code: code.trim(),
      password: password,
    );
  }
}
