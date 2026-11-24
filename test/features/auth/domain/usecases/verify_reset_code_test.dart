import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/verify_reset_code.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repo;
  late VerifyResetCode useCase;

  setUp(() {
    repo = MockAuthRepository();
    useCase = VerifyResetCode(repo);
  });

  const invalid =
      Left<Failure, String>(ValidationFailure('Enter the 4-digit code'));

  test('returns the reset token for a valid code', () async {
    when(() => repo.verifyResetCode(
          userId: any(named: 'userId'),
          code: any(named: 'code'),
        )).thenAnswer((_) async => const Right<Failure, String>('tok'));

    final result = await useCase(userId: 'IM077', code: ' 8422 ');

    expect(result, const Right<Failure, String>('tok'));
    verify(() => repo.verifyResetCode(userId: 'IM077', code: '8422'))
        .called(1);
  });

  test('rejects a code that is too short', () async {
    expect(await useCase(userId: 'IM077', code: '842'), invalid);
  });

  test('rejects a code that is too long', () async {
    expect(await useCase(userId: 'IM077', code: '84221'), invalid);
  });

  test('rejects non-digits without calling the repository', () async {
    expect(await useCase(userId: 'IM077', code: '84a2'), invalid);
    verifyNever(() => repo.verifyResetCode(
        userId: any(named: 'userId'), code: any(named: 'code')));
  });
}