import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';
import 'package:harvest_haven_mobile/features/auth/domain/repositories/auth_repository.dart';

class SignIn {
  SignIn(this._repository);
  final AuthRepository _repository;

  Future<Either<Failure, User>> call({
    required String username,
    required String password,
  }) async {
    final error = Validators.required(username, 'Enter your username') ??
        Validators.required(password, 'Enter your password');
    if (error != null) return Left(ValidationFailure(error));

    return _repository.signIn(username: username.trim(), password: password);
  }
}