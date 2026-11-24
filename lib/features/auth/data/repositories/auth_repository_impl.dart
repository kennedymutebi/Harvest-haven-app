import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/storage/secure_storage.dart';
import 'package:harvest_haven_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';
import 'package:harvest_haven_mobile/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required SecureStore store,
  })  : _remote = remote,
        _store = store;

  final AuthRemoteDataSource _remote;
  final SecureStore _store;

  @override
  Future<Either<Failure, User>> signIn({
    required String username,
    required String password,
  }) =>
      _guard<User>(() async {
        final model =
            await _remote.signIn(username: username, password: password);
        await _store.saveToken(model.token);
        return model;
      });

  @override
  Future<Either<Failure, User>> signUp({
    required String username,
    required String userId,
    required String password,
  }) =>
      _guard<User>(() async {
        final model = await _remote.signUp(
            username: username, userId: userId, password: password);
        await _store.saveToken(model.token);
        return model;
      });

  @override
  Future<Either<Failure, Unit>> requestResetCode({
    required String userId,
    required String email,
  }) =>
      _guard<Unit>(() async {
        await _remote.requestResetCode(userId: userId, email: email);
        return unit;
      });

  @override
  Future<Either<Failure, String>> verifyResetCode({
    required String userId,
    required String code,
  }) =>
      _guard<String>(
          () => _remote.verifyResetCode(userId: userId, code: code));

  @override
  Future<Either<Failure, Unit>> changePassword({
    required String resetToken,
    required String newPassword,
  }) =>
      _guard<Unit>(() async {
        await _remote.changePassword(
            resetToken: resetToken, newPassword: newPassword);
        return unit;
      });

  /// Turns exceptions from the data layer into Failures.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}