import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart'
    show AuthStatus;
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/forgot_password_cubit.dart';

import '../../../../helpers/forgot_password_kit.dart';

void main() {
  late ForgotKit kit;

  setUp(() => kit = ForgotKit());

  const sent = ForgotPasswordState(
    status: AuthStatus.success,
    step: ResetStep.codeSent,
    userId: 'IM077',
    email: 'a@b.com',
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'requestCode emits [loading, success(codeSent)] and keeps userId/email',
    build: () {
      kit.stubRequest(Right<Failure, Unit>(unit));
      return kit.cubit;
    },
    act: (c) => c.requestCode(userId: ' IM077 ', email: ' a@b.com '),
    expect: () => const [
      ForgotPasswordState(
        status: AuthStatus.loading,
        userId: 'IM077',
        email: 'a@b.com',
      ),
      sent,
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'requestCode emits failure with the message',
    build: () {
      kit.stubRequest(const Left<Failure, Unit>(ServerFailure('not found')));
      return kit.cubit;
    },
    act: (c) => c.requestCode(userId: 'XX1', email: 'a@b.com'),
    expect: () => const [
      ForgotPasswordState(
        status: AuthStatus.loading,
        userId: 'XX1',
        email: 'a@b.com',
      ),
      ForgotPasswordState(
        status: AuthStatus.failure,
        message: 'not found',
        userId: 'XX1',
        email: 'a@b.com',
      ),
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'resendCode keeps the step and adds a notice',
    build: () {
      kit.stubRequest(Right<Failure, Unit>(unit));
      return kit.cubit;
    },
    seed: () => sent,
    act: (c) => c.resendCode(),
    expect: () => const [
      ForgotPasswordState(
        status: AuthStatus.loading,
        step: ResetStep.codeSent,
        userId: 'IM077',
        email: 'a@b.com',
      ),
      ForgotPasswordState(
        status: AuthStatus.success,
        step: ResetStep.codeSent,
        message: 'A new code has been sent',
        userId: 'IM077',
        email: 'a@b.com',
      ),
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'verifyCode stores the reset token',
    build: () {
      kit.stubVerify(const Right<Failure, String>('tok'));
      return kit.cubit;
    },
    seed: () => sent,
    act: (c) => c.verifyCode('8422'),
    expect: () => const [
      ForgotPasswordState(
        status: AuthStatus.loading,
        step: ResetStep.codeSent,
        userId: 'IM077',
        email: 'a@b.com',
      ),
      ForgotPasswordState(
        status: AuthStatus.success,
        step: ResetStep.codeVerified,
        userId: 'IM077',
        email: 'a@b.com',
        resetToken: 'tok',
      ),
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'verifyCode emits failure for a wrong code',
    build: () {
      kit.stubVerify(
          const Left<Failure, String>(ServerFailure('Invalid or expired code')));
      return kit.cubit;
    },
    seed: () => sent,
    act: (c) => c.verifyCode('0000'),
    expect: () => const [
      ForgotPasswordState(
        status: AuthStatus.loading,
        step: ResetStep.codeSent,
        userId: 'IM077',
        email: 'a@b.com',
      ),
      ForgotPasswordState(
        status: AuthStatus.failure,
        step: ResetStep.codeSent,
        message: 'Invalid or expired code',
        userId: 'IM077',
        email: 'a@b.com',
      ),
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'changePassword ends in passwordChanged',
    build: () {
      kit.stubChange(Right<Failure, Unit>(unit));
      return kit.cubit;
    },
    seed: () => const ForgotPasswordState(
      status: AuthStatus.success,
      step: ResetStep.codeVerified,
      userId: 'IM077',
      email: 'a@b.com',
      resetToken: 'tok',
    ),
    act: (c) =>
        c.changePassword(newPassword: '123456', confirmPassword: '123456'),
    expect: () => const [
      ForgotPasswordState(
        status: AuthStatus.loading,
        step: ResetStep.codeVerified,
        userId: 'IM077',
        email: 'a@b.com',
        resetToken: 'tok',
      ),
      ForgotPasswordState(
        status: AuthStatus.success,
        step: ResetStep.passwordChanged,
        userId: 'IM077',
        email: 'a@b.com',
        resetToken: 'tok',
      ),
    ],
  );
}