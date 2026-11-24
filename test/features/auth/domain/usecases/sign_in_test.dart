import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/sign_in.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repo;
  late SignIn signIn;

  const user = User(id: '1', username: 'kennedy', fullName: 'Mutebi Kennedy');

  setUp(() {
    repo = MockAuthRepository();
    signIn = SignIn(repo);
  });

  test('returns the user when the repository succeeds', () async {
    when(() => repo.signIn(
          username: any(named: 'username'),
          password: any(named: 'password'),
        )).thenAnswer((_) async => const Right<Failure, User>(user));

    final result = await signIn(username: ' kennedy ', password: '123456');

    expect(result, const Right<Failure, User>(user));
    verify(() => repo.signIn(username: 'kennedy', password: '123456'))
        .called(1);
  });

  test('rejects an empty username without calling the repository', () async {
    final result = await signIn(username: '  ', password: '123456');

    expect(result,
        const Left<Failure, User>(ValidationFailure('Enter your username')));
    verifyNever(() => repo.signIn(
        username: any(named: 'username'), password: any(named: 'password')));
  });

  test('rejects an empty password', () async {
    final result = await signIn(username: 'kennedy', password: '');

    expect(result,
        const Left<Failure, User>(ValidationFailure('Enter your password')));
  });

  test('passes repository failures through', () async {
    when(() => repo.signIn(
          username: any(named: 'username'),
          password: any(named: 'password'),
        )).thenAnswer((_) async =>
        const Left<Failure, User>(UnauthorizedFailure('bad')));

    final result = await signIn(username: 'kennedy', password: 'wrong');

    expect(result, const Left<Failure, User>(UnauthorizedFailure('bad')));
  });
}