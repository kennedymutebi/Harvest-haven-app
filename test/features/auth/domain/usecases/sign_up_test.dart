import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/sign_up.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repo;
  late SignUp signUp;

  const user = User(id: 'IM077', username: 'kennedy', fullName: 'kennedy');

  setUp(() {
    repo = MockAuthRepository();
    signUp = SignUp(repo);
  });

  Future<Either<Failure, User>> call({
    String username = 'kennedy',
    String userId = 'IM077',
    String code = '123456',
    String password = '123456',
    String confirm = '123456',
    bool terms = true,
  }) =>
      signUp(
        username: username,
        userId: userId,
        code: code,
        password: password,
        confirmPassword: confirm,
        acceptedTerms: terms,
      );

  Matcher failsWith(String message) =>
      equals(Left<Failure, User>(ValidationFailure(message)));

  test('calls the repository with trimmed values when valid', () async {
    when(() => repo.signUp(
          username: any(named: 'username'),
          userId: any(named: 'userId'),
          code: any(named: 'code'),
          password: any(named: 'password'),
        )).thenAnswer((_) async => const Right<Failure, User>(user));

    final result = await call(
      username: ' kennedy ',
      userId: ' IM077 ',
      code: ' 123456 ',
    );

    expect(result, const Right<Failure, User>(user));
    verify(() => repo.signUp(
          username: 'kennedy',
          userId: 'IM077',
          code: '123456',
          password: '123456',
        )).called(1);
  });

  test('rejects an empty username', () async {
    expect(await call(username: ' '),
        failsWith('Enter the username given by admin'));
  });

  test('rejects an empty user ID', () async {
    expect(await call(userId: ''),
        failsWith('Enter the user ID given by admin'));
  });

  test('rejects an empty activation code', () async {
    expect(await call(code: ' '),
        failsWith('Enter the activation code given by admin'));
  });

  test('rejects a short password', () async {
    expect(await call(password: '123', confirm: '123'),
        failsWith('Password must be at least 6 characters'));
  });

  test('rejects mismatching passwords', () async {
    expect(await call(confirm: '654321'), failsWith('Passwords do not match'));
  });

  test('rejects when terms are not accepted', () async {
    expect(await call(terms: false),
        failsWith('Accept the Terms and Conditions to continue'));
    verifyNever(() => repo.signUp(
          username: any(named: 'username'),
          userId: any(named: 'userId'),
          code: any(named: 'code'),
          password: any(named: 'password'),
        ));
  });
}
