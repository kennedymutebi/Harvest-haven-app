import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/sign_up_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSignUp signUp;

  const user = User(id: 'IM077', username: 'kennedy', fullName: 'kennedy');

  setUp(() => signUp = MockSignUp());

  void stubSignUp(Future<Either<Failure, User>> Function() answer) =>
      when(() => signUp(
            username: any(named: 'username'),
            userId: any(named: 'userId'),
            code: any(named: 'code'),
            password: any(named: 'password'),
            confirmPassword: any(named: 'confirmPassword'),
            acceptedTerms: any(named: 'acceptedTerms'),
          )).thenAnswer((_) => answer());

  void verifySignUpNeverCalled() => verifyNever(() => signUp(
        username: any(named: 'username'),
        userId: any(named: 'userId'),
        code: any(named: 'code'),
        password: any(named: 'password'),
        confirmPassword: any(named: 'confirmPassword'),
        acceptedTerms: any(named: 'acceptedTerms'),
      ));

  Future<void> pumpPage(
    WidgetTester tester, {
    VoidCallback? onSuccess,
    VoidCallback? onSignIn,
  }) async {
    tester.view.physicalSize = const Size(1290, 2796); // 430 x 932 at 3x
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<SignUpCubit>(
          create: (_) => SignUpCubit(signUp: signUp),
          child: SignUpPage(
            onSuccess: onSuccess ?? () {},
            onSignIn: onSignIn ?? () {},
          ),
        ),
      ),
    );
  }

  Future<void> tapSignUp(WidgetTester tester) async {
    final button = find.widgetWithText(AppButton, 'Sign up');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
  }

  Future<void> fillForm(
    WidgetTester tester, {
    String code = '123456',
    String confirm = '123456',
  }) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'kennedy');
    await tester.enterText(fields.at(1), 'IM077');
    await tester.enterText(fields.at(2), code);
    await tester.enterText(fields.at(3), '123456');
    await tester.enterText(fields.at(4), confirm);
  }

  Future<void> acceptTerms(WidgetTester tester) async {
    final box = find.byKey(const Key('terms_checkbox'));
    await tester.ensureVisible(box);
    await tester.tap(box);
    await tester.pump();
  }

  testWidgets('shows the texts and five fields including activation code', (tester) async {
    await pumpPage(tester);

    expect(find.text('Welcome to us,'), findsOneWidget);
    expect(find.text('Hello there, create New account'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(5));
    expect(find.byKey(const Key('sign_up_code_field')), findsOneWidget);
  });

  testWidgets('shows errors and calls nothing when the form is empty',
      (tester) async {
    await pumpPage(tester);

    await tapSignUp(tester);

    expect(find.text('Enter the username given by admin'), findsOneWidget);
    expect(find.text('Enter the user ID given by admin'), findsOneWidget);
    expect(find.text('Enter the activation code given by admin'), findsOneWidget);
    expect(find.text('Enter a password'), findsOneWidget);
    expect(find.text('Accept the Terms and Conditions to continue'),
        findsOneWidget);
    verifySignUpNeverCalled();
  });

  testWidgets('shows an error when passwords do not match', (tester) async {
    await pumpPage(tester);

    await fillForm(tester, confirm: '654321');
    await tapSignUp(tester);

    expect(find.text('Passwords do not match'), findsOneWidget);
    verifySignUpNeverCalled();
  });

  testWidgets('does not submit until the terms are accepted', (tester) async {
    await pumpPage(tester);

    await fillForm(tester);
    await tapSignUp(tester);

    expect(find.text('Accept the Terms and Conditions to continue'),
        findsOneWidget);
    verifySignUpNeverCalled();
  });

  testWidgets('submits the typed values including activation code when valid',
      (tester) async {
    stubSignUp(() async => const Right(user));
    await pumpPage(tester);

    await fillForm(tester);
    await acceptTerms(tester);
    await tapSignUp(tester);

    verify(() => signUp(
          username: 'kennedy',
          userId: 'IM077',
          code: '123456',
          password: '123456',
          confirmPassword: '123456',
          acceptedTerms: true,
        )).called(1);
  });

  testWidgets('calls onSuccess after a successful sign up', (tester) async {
    stubSignUp(() async => const Right(user));
    var succeeded = false;
    await pumpPage(tester, onSuccess: () => succeeded = true);

    await fillForm(tester);
    await acceptTerms(tester);
    await tapSignUp(tester);
    await tester.pump();

    expect(succeeded, isTrue);
  });

  testWidgets('shows the failure message in a snackbar', (tester) async {
    stubSignUp(() async => const Left(ServerFailure('check with admin')));
    await pumpPage(tester);

    await fillForm(tester);
    await acceptTerms(tester);
    await tapSignUp(tester);
    await tester.pump();
    await tester.pump();

    expect(find.text('check with admin'), findsOneWidget);
  });

  testWidgets('shows a spinner while signing up', (tester) async {
    final completer = Completer<Either<Failure, User>>();
    stubSignUp(() => completer.future);
    await pumpPage(tester);

    await fillForm(tester);
    await acceptTerms(tester);
    await tapSignUp(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(const Right(user));
    await tester.pump();
  });

  testWidgets('Sign In link calls onSignIn', (tester) async {
    var tapped = false;
    await pumpPage(tester, onSignIn: () => tapped = true);

    final link = find.text('Sign In');
    await tester.ensureVisible(link);
    await tester.tap(link);

    expect(tapped, isTrue);
  });
}
