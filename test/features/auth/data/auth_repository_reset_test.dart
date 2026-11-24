import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockAuthRemoteDataSource remote;
  late MockSecureStore store;
  late AuthRepositoryImpl repo;

  setUp(() {
    remote = MockAuthRemoteDataSource();
    store = MockSecureStore();
    repo = AuthRepositoryImpl(remote: remote, store: store);
  });

  group('requestResetCode', () {
    Future<void> call() =>
        remote.requestResetCode(userId: any(named: 'userId'), email: any(named: 'email'));

    test('returns unit on success', () async {
      when(call).thenAnswer((_) async {});

      final result =
          await repo.requestResetCode(userId: 'IM077', email: 'a@b.com');

      expect(result, Right<Failure, Unit>(unit));
    });

    test('maps ServerException to ServerFailure', () async {
      when(call).thenThrow(const ServerException('not found'));

      final result =
          await repo.requestResetCode(userId: 'XX', email: 'a@b.com');

      expect(result, const Left<Failure, Unit>(ServerFailure('not found')));
    });

    test('maps NetworkException to NetworkFailure', () async {
      when(call).thenThrow(const NetworkException('offline'));

      final result =
          await repo.requestResetCode(userId: 'IM077', email: 'a@b.com');

      expect(result, const Left<Failure, Unit>(NetworkFailure('offline')));
    });
  });

  group('verifyResetCode', () {
    Future<String> call() => remote.verifyResetCode(
        userId: any(named: 'userId'), code: any(named: 'code'));

    test('returns the reset token on success', () async {
      when(call).thenAnswer((_) async => 'tok');

      final result = await repo.verifyResetCode(userId: 'IM077', code: '8422');

      expect(result, const Right<Failure, String>('tok'));
    });

    test('maps ServerException to ServerFailure', () async {
      when(call).thenThrow(const ServerException('Invalid or expired code'));

      final result = await repo.verifyResetCode(userId: 'IM077', code: '0000');

      expect(
          result,
          const Left<Failure, String>(
              ServerFailure('Invalid or expired code')));
    });
  });

  group('changePassword', () {
    Future<void> call() => remote.changePassword(
        resetToken: any(named: 'resetToken'),
        newPassword: any(named: 'newPassword'));

    test('returns unit on success', () async {
      when(call).thenAnswer((_) async {});

      final result =
          await repo.changePassword(resetToken: 'tok', newPassword: '123456');

      expect(result, Right<Failure, Unit>(unit));
    });

    test('maps ServerException to ServerFailure', () async {
      when(call).thenThrow(const ServerException('expired'));

      final result =
          await repo.changePassword(resetToken: 'tok', newPassword: '123456');

      expect(result, const Left<Failure, Unit>(ServerFailure('expired')));
    });
  });
}