import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/features/auth/domain/repositories/auth_repository.dart';

class RequestResetCode {
  RequestResetCode(this._repository);
  final AuthRepository _repository;

  Future<Either<Failure, Unit>> call({
    required String userId,
    required String email,
  }) async {
    final error = Validators.required(userId, 'Enter your user ID') ??
        Validators.email(email, 'Enter a valid email address');
    if (error != null) return Left(ValidationFailure(error));

    return _repository.requestResetCode(
        userId: userId.trim(), email: email.trim());
  }
}