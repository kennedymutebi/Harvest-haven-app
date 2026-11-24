import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/change_password.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repo;
  late ChangePassword useCase;

  setUp(() {
    repo = MockAuthRepository();
    useCase = ChangePassword(repo);
  });

  Future<Either<Failure, Unit>> call({
    String newPassword = '123456',
    String confirm = '123456',
  }) =>
      useCase(
        resetToken: 'tok',
        newPassword: newPassword,
        confirmPassword: confirm,
      );

  Either<Failure, Unit> failsWith(String message) =>
      Left<Failure, Unit>(ValidationFailure(message));

  test('calls the repository when valid', () async {
    when(() => repo.changePassword(
          resetToken: any(named: 'resetToken'),
          newPassword: any(named: 'newPassword'),
        )).thenAnswer((_) async => Right<Failure, Unit>(unit));

    final result = await call();

    expect(result, Right<Failure, Unit>(unit));
    verify(() => repo.changePassword(resetToken: 'tok', newPassword: '123456'))
        .called(1);
  });

  test('rejects an empty password', () async {
    expect(await call(newPassword: '', confirm: ''),
        failsWith('Enter a new password'));
  });

  test('rejects a short password', () async {
    expect(await call(newPassword: '123', confirm: '123'),
        failsWith('Password must be at least 6 characters'));
  });

  test('rejects mismatching passwords', () async {
    expect(await call(confirm: '654321'), failsWith('Passwords do not match'));
    verifyNever(() => repo.changePassword(
        resetToken: any(named: 'resetToken'),
        newPassword: any(named: 'newPassword')));
  });
}