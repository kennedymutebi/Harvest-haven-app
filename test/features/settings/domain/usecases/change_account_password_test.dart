import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/change_account_password.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSettingsRepository repo;
  late ChangeAccountPassword usecase;

  setUp(() {
    repo = MockSettingsRepository();
    usecase = ChangeAccountPassword(repo);
  });

  test('rejects empty current password', () async {
    final result = await usecase(
      currentPassword: '',
      newPassword: 'newpassword',
      confirmPassword: 'newpassword',
    );

    expect(
      result,
      const Left<Failure, Unit>(
        ValidationFailure('Enter your recent password'),
      ),
    );
  });

  test('rejects short new password', () async {
    final result = await usecase(
      currentPassword: 'oldpassword',
      newPassword: '123',
      confirmPassword: '123',
    );

    expect(
      result,
      const Left<Failure, Unit>(
        ValidationFailure('Password must be at least 6 characters'),
      ),
    );
  });

  test('rejects mismatching confirmation password', () async {
    final result = await usecase(
      currentPassword: 'oldpassword',
      newPassword: 'newpassword',
      confirmPassword: 'different',
    );

    expect(
      result,
      const Left<Failure, Unit>(ValidationFailure('Passwords do not match')),
    );
  });

  test('delegates valid request to repository', () async {
    when(
      () => repo.changePassword(
        currentPassword: 'oldpassword',
        newPassword: 'newpassword',
      ),
    ).thenAnswer((_) async => const Right(unit));

    final result = await usecase(
      currentPassword: 'oldpassword',
      newPassword: 'newpassword',
      confirmPassword: 'newpassword',
    );

    expect(result, const Right<Failure, Unit>(unit));
    verify(
      () => repo.changePassword(
        currentPassword: 'oldpassword',
        newPassword: 'newpassword',
      ),
    ).called(1);
  });
}
