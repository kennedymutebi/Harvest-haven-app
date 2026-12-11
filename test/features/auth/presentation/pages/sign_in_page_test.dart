import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/sign_in_page.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/widgets/padlock_illustration.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSignIn signIn;

  const user = User(id: '1', username: 'kennedy', fullName: 'Mutebi Kennedy');

  setUp(() => signIn = MockSignIn());

  void stubSignIn(Future<Either<Failure, User>> Function() answer) =>
      when(() => signIn(
            username: any(named: 'username'),
            password: any(named: 'password'),
          )).thenAnswer((_) => answer());

  void verifySignInNeverCalled() => verifyNever(() => signIn(
        username: any(named: 'username'),
        password: any(named: 'password'),
      ));

  Future<void> pumpPage(
    WidgetTester tester, {
    VoidCallback? onSuccess,
    VoidCallback? onSignUp,
  }) async {
    tester.view.physicalSize = const Size(1290, 2796); // 430 x 932 at 3x
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(signIn: signIn),
          child: SignInPage(
            onSuccess: onSuccess ?? () {},
            onSignUp: onSignUp ?? () {},
            onForgotPassword: () {},
          ),
        ),
      ),
    );
  }

  Future<void> tapSignIn(WidgetTester tester) async {
    final button = find.widgetWithText(AppButton, 'Sign in');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
  }

  Future<void> fillForm(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).at(0), 'kennedy');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
  }

  testWidgets('shows the welcome texts and both fields', (tester) async {
    await pumpPage(tester);

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Hello there, sign in to continue'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('shows errors and calls nothing when fields are empty',
      (tester) async {
    await pumpPage(tester);

    await tapSignIn(tester);

    expect(find.text('Enter your username'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    verifySignInNeverCalled();
  });

  testWidgets('calls sign in with the typed values', (tester) async {
    stubSignIn(() async => const Right(user));
    await pumpPage(tester);

    await fillForm(tester);
    await tapSignIn(tester);

    verify(() => signIn(username: 'kennedy', password: '123456')).called(1);
  });

  testWidgets('calls onSuccess after a successful sign in', (tester) async {
    stubSignIn(() async => const Right(user));
    var succeeded = false;
    await pumpPage(tester, onSuccess: () => succeeded = true);

    await fillForm(tester);
    await tapSignIn(tester);
    await tester.pump();

    expect(succeeded, isTrue);
  });

  testWidgets('shows the failure message in a snackbar', (tester) async {
    stubSignIn(() async => const Left(UnauthorizedFailure('bad login')));
    await pumpPage(tester);

    await fillForm(tester);
    await tapSignIn(tester);
    await tester.pump();
    await tester.pump();

    expect(find.text('bad login'), findsOneWidget);
  });

  testWidgets('shows a spinner while signing in', (tester) async {
    final completer = Completer<Either<Failure, User>>();
    stubSignIn(() => completer.future);
    await pumpPage(tester);

    await fillForm(tester);
    await tapSignIn(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(const Right(user));
    await tester.pump();
  });

  testWidgets('Sign Up link calls onSignUp', (tester) async {
    var tapped = false;
    await pumpPage(tester, onSignUp: () => tapped = true);

    final link = find.text('Sign Up');
    await tester.ensureVisible(link);
    await tester.tap(link);

    expect(tapped, isTrue);
  });

  testWidgets('renders CustomPaint padlock fallback cleanly on compact Android width',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920); // 360 x 640 at 3x
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(signIn: signIn),
          child: SignInPage(
            onSuccess: () {},
            onSignUp: () {},
            onForgotPassword: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PadlockIllustration), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}