import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSignUp signUp;

  const user = User(id: 'IM077', username: 'kennedy', fullName: 'kennedy');

  setUp(() => signUp = MockSignUp());

  void stub(Either<Failure, User> result) =>
      when(() => signUp(
            username: any(named: 'username'),
            userId: any(named: 'userId'),
            code: any(named: 'code'),
            password: any(named: 'password'),
            confirmPassword: any(named: 'confirmPassword'),
            acceptedTerms: any(named: 'acceptedTerms'),
          )).thenAnswer((_) async => result);

  Future<void> submit(SignUpCubit c) => c.signUp(
        username: 'kennedy',
        userId: 'IM077',
        code: '123456',
        password: '123456',
        confirmPassword: '123456',
        acceptedTerms: true,
      );

  blocTest<SignUpCubit, AuthState>(
    'emits [loading, success] when sign up works',
    build: () {
      stub(const Right(user));
      return SignUpCubit(signUp: signUp);
    },
    act: submit,
    expect: () => const [
      AuthState(status: AuthStatus.loading),
      AuthState(status: AuthStatus.success, user: user),
    ],
  );

  blocTest<SignUpCubit, AuthState>(
    'emits [loading, failure] with the message when sign up fails',
    build: () {
      stub(const Left(ServerFailure('not found')));
      return SignUpCubit(signUp: signUp);
    },
    act: submit,
    expect: () => const [
      AuthState(status: AuthStatus.loading),
      AuthState(status: AuthStatus.failure, message: 'not found'),
    ],
  );
}
