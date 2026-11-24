import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';

/// Runs [call] and turns the data-layer exceptions into Failures.
/// Every repository uses this, so error mapping lives in ONE place.
Future<Either<Failure, T>> guardCall<T>(Future<T> Function() call) async {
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