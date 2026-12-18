import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/auth/data/models/user_model.dart';
import 'package:harvest_haven_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockAuthRemoteDataSource remote;
  late MockSecureStore store;
  late AuthRepositoryImpl repo;

  const model = UserModel(
    id: '1',
    username: 'kennedy',
    fullName: 'Mutebi Kennedy',
    token: 'tok',
    refreshToken: 'ref-tok',
  );

  setUp(() {
    remote = MockAuthRemoteDataSource();
    store = MockSecureStore();
    repo = AuthRepositoryImpl(remote: remote, store: store);
    when(() => store.saveToken(any())).thenAnswer((_) async {});
    when(() => store.saveRefreshToken(any())).thenAnswer((_) async {});
    when(() => store.readRefreshToken()).thenAnswer((_) async => 'ref-tok');
    when(() => store.clear()).thenAnswer((_) async {});
  });

  group('signIn', () {
    void stubError(Object error) => when(() => remote.signIn(
          username: any(named: 'username'),
          password: any(named: 'password'),
        )).thenThrow(error);

    test('saves access & refresh tokens and returns the user on success', () async {
      when(() => remote.signIn(
            username: any(named: 'username'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => model);

      final result =
          await repo.signIn(username: 'kennedy', password: '123456');

      expect(result, const Right<Failure, User>(model));
      verify(() => store.saveToken('tok')).called(1);
      verify(() => store.saveRefreshToken('ref-tok')).called(1);
    });

    test('maps UnauthorizedException to UnauthorizedFailure', () async {
      stubError(const UnauthorizedException('bad'));

      final result = await repo.signIn(username: 'a', password: 'b');

      expect(result, const Left<Failure, User>(UnauthorizedFailure('bad')));
      verifyNever(() => store.saveToken(any()));
    });

    test('maps NetworkException to NetworkFailure', () async {
      stubError(const NetworkException('offline'));

      final result = await repo.signIn(username: 'a', password: 'b');

      expect(result, const Left<Failure, User>(NetworkFailure('offline')));
    });

    test('maps ServerException to ServerFailure', () async {
      stubError(const ServerException('boom'));

      final result = await repo.signIn(username: 'a', password: 'b');

      expect(result, const Left<Failure, User>(ServerFailure('boom')));
    });
  });

  group('signUp', () {
    test('saves tokens and returns the user on success', () async {
      when(() => remote.signUp(
            username: any(named: 'username'),
            userId: any(named: 'userId'),
            code: any(named: 'code'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => model);

      final result = await repo.signUp(
        username: 'kennedy',
        userId: 'IM077',
        code: '123456',
        password: '123456',
      );

      expect(result, const Right<Failure, User>(model));
      verify(() => store.saveToken('tok')).called(1);
      verify(() => store.saveRefreshToken('ref-tok')).called(1);
    });

    test('maps ServerException to ServerFailure', () async {
      when(() => remote.signUp(
            username: any(named: 'username'),
            userId: any(named: 'userId'),
            code: any(named: 'code'),
            password: any(named: 'password'),
          )).thenThrow(const ServerException('not found'));

      final result = await repo.signUp(
        username: 'a',
        userId: 'bad',
        code: '000000',
        password: '123456',
      );

      expect(result, const Left<Failure, User>(ServerFailure('not found')));
      verifyNever(() => store.saveToken(any()));
    });
  });

  group('logout', () {
    test('calls remote logout and always clears store', () async {
      when(() => remote.logout(refreshToken: any(named: 'refreshToken')))
          .thenAnswer((_) async {});

      final result = await repo.logout();

      expect(result, const Right<Failure, Unit>(unit));
      verify(() => remote.logout(refreshToken: 'ref-tok')).called(1);
      verify(() => store.clear()).called(1);
    });
  });
}
