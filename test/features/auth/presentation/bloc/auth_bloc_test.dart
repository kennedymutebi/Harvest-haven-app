import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSignIn signIn;

  const user = User(id: '1', username: 'kennedy', fullName: 'Mutebi Kennedy');

  setUp(() => signIn = MockSignIn());

  blocTest<AuthBloc, AuthState>(
    'emits [loading, success] when sign in works',
    build: () {
      when(() => signIn(
            username: any(named: 'username'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => const Right<Failure, User>(user));
      return AuthBloc(signIn: signIn);
    },
    act: (bloc) =>
        bloc.add(const SignInSubmitted(username: 'kennedy', password: '1')),
    expect: () => const [
      AuthState(status: AuthStatus.loading),
      AuthState(status: AuthStatus.success, user: user),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'emits [loading, failure] with the message when sign in fails',
    build: () {
      when(() => signIn(
            username: any(named: 'username'),
            password: any(named: 'password'),
          )).thenAnswer((_) async =>
          const Left<Failure, User>(UnauthorizedFailure('bad')));
      return AuthBloc(signIn: signIn);
    },
    act: (bloc) =>
        bloc.add(const SignInSubmitted(username: 'kennedy', password: 'x')),
    expect: () => const [
      AuthState(status: AuthStatus.loading),
      AuthState(status: AuthStatus.failure, message: 'bad'),
    ],
  );
}