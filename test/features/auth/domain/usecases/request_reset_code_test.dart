import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/request_reset_code.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repo;
  late RequestResetCode useCase;

  setUp(() {
    repo = MockAuthRepository();
    useCase = RequestResetCode(repo);
  });

  void stubRepo() => when(() => repo.requestResetCode(
        userId: any(named: 'userId'),
        email: any(named: 'email'),
      )).thenAnswer((_) async => Right<Failure, Unit>(unit));

  test('calls the repository with trimmed values when valid', () async {
    stubRepo();

    final result = await useCase(userId: ' IM077 ', email: ' a@b.com ');

    expect(result, Right<Failure, Unit>(unit));
    verify(() => repo.requestResetCode(userId: 'IM077', email: 'a@b.com'))
        .called(1);
  });

  test('rejects an empty user ID', () async {
    final result = await useCase(userId: ' ', email: 'a@b.com');

    expect(result,
        const Left<Failure, Unit>(ValidationFailure('Enter your user ID')));
  });

  test('rejects an invalid email without calling the repository', () async {
    final result = await useCase(userId: 'IM077', email: 'not-an-email');

    expect(
        result,
        const Left<Failure, Unit>(
            ValidationFailure('Enter a valid email address')));
    verifyNever(() => repo.requestResetCode(
        userId: any(named: 'userId'), email: any(named: 'email')));
  });

  test('passes repository failures through', () async {
    when(() => repo.requestResetCode(
          userId: any(named: 'userId'),
          email: any(named: 'email'),
        )).thenAnswer(
        (_) async => const Left<Failure, Unit>(ServerFailure('not found')));

    final result = await useCase(userId: 'XX1', email: 'a@b.com');

    expect(result, const Left<Failure, Unit>(ServerFailure('not found')));
  });
}