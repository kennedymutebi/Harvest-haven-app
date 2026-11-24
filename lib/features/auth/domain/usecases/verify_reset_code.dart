import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/auth/domain/repositories/auth_repository.dart';

class VerifyResetCode {
  VerifyResetCode(this._repository);
  final AuthRepository _repository;

  static const codeLength = 4;
  static final _digits = RegExp(r'^\d+$');

  Future<Either<Failure, String>> call({
    required String userId,
    required String code,
  }) async {
    final trimmed = code.trim();
    if (trimmed.length != codeLength || !_digits.hasMatch(trimmed)) {
      return const Left(ValidationFailure('Enter the 4-digit code'));
    }
    return _repository.verifyResetCode(userId: userId, code: trimmed);
  }
}