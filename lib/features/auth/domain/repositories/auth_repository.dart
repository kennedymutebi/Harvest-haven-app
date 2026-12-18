import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> signIn({
    required String username,
    required String password,
  });

  Future<Either<Failure, User>> signUp({
    required String username,
    required String userId,
    required String code,
    required String password,
  });

  Future<Either<Failure, Unit>> requestResetCode({
    required String userId,
    required String email,
  });

  /// Returns a reset token to use in [changePassword].
  Future<Either<Failure, String>> verifyResetCode({
    required String userId,
    required String code,
  });

  Future<Either<Failure, Unit>> changePassword({
    required String resetToken,
    required String newPassword,
  });

  Future<Either<Failure, Unit>> logout();
}
