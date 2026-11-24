import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/forgot_password_cubit.dart';
import 'package:mocktail/mocktail.dart';

import 'mocks.dart';

/// A real ForgotPasswordCubit wired to mocked use cases.
class ForgotKit {
  ForgotKit() {
    cubit = ForgotPasswordCubit(
      requestResetCode: requestMock,
      verifyResetCode: verifyMock,
      changePassword: changeMock,
    );
  }

  final requestMock = MockRequestResetCode();
  final verifyMock = MockVerifyResetCode();
  final changeMock = MockChangePassword();
  late final ForgotPasswordCubit cubit;

  void stubRequest(Either<Failure, Unit> result) => when(() => requestMock(
        userId: any(named: 'userId'),
        email: any(named: 'email'),
      )).thenAnswer((_) async => result);

  void stubVerify(Either<Failure, String> result) => when(() => verifyMock(
        userId: any(named: 'userId'),
        code: any(named: 'code'),
      )).thenAnswer((_) async => result);

  void stubChange(Either<Failure, Unit> result) => when(() => changeMock(
        resetToken: any(named: 'resetToken'),
        newPassword: any(named: 'newPassword'),
        confirmPassword: any(named: 'confirmPassword'),
      )).thenAnswer((_) async => result);

  /// Puts the cubit in the "code sent" state.
  Future<void> reachCodeSent() async {
    stubRequest(Right<Failure, Unit>(unit));
    await cubit.requestCode(userId: 'IM077', email: 'a@b.com');
  }

  /// Puts the cubit in the "code verified" state (token = 'tok').
  Future<void> reachCodeVerified() async {
    await reachCodeSent();
    stubVerify(const Right<Failure, String>('tok'));
    await cubit.verifyCode('8422');
  }

  Future<void> pump(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(1290, 2796); // 430 x 932 at 3x
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<ForgotPasswordCubit>.value(
          value: cubit,
          child: page,
        ),
      ),
    );
  }
}

/// Scrolls to a widget and taps it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pump();
}