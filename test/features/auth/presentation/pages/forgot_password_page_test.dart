import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/forgot_password_kit.dart';

void main() {
  late ForgotKit kit;

  setUp(() => kit = ForgotKit());

  Future<void> pumpPage(WidgetTester tester, {VoidCallback? onCodeSent}) =>
      kit.pump(tester, ForgotPasswordPage(onCodeSent: onCodeSent ?? () {}));

  Future<void> fillForm(WidgetTester tester,
      {String email = 'a@b.com'}) async {
    await tester.enterText(find.byType(TextFormField).at(0), 'IM077');
    await tester.enterText(find.byType(TextFormField).at(1), email);
  }

  Finder sendButton() => find.widgetWithText(AppButton, 'Send');

  void verifyRequestNeverCalled() => verifyNever(() => kit.requestMock(
        userId: any(named: 'userId'),
        email: any(named: 'email'),
      ));

  testWidgets('shows the labels and two fields', (tester) async {
    await pumpPage(tester);

    expect(find.text('Type your User ID'), findsOneWidget);
    expect(find.text('Type your Email'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('shows errors and calls nothing when empty', (tester) async {
    await pumpPage(tester);

    await tapVisible(tester, sendButton());

    expect(find.text('Enter your user ID'), findsOneWidget);
    expect(find.text('Enter a valid email address'), findsOneWidget);
    verifyRequestNeverCalled();
  });

  testWidgets('rejects a malformed email', (tester) async {
    await pumpPage(tester);

    await fillForm(tester, email: 'not-an-email');
    await tapVisible(tester, sendButton());

    expect(find.text('Enter a valid email address'), findsOneWidget);
    verifyRequestNeverCalled();
  });

  testWidgets('sends the values and calls onCodeSent', (tester) async {
    kit.stubRequest(Right<Failure, Unit>(unit));
    var sent = false;
    await pumpPage(tester, onCodeSent: () => sent = true);

    await fillForm(tester);
    await tapVisible(tester, sendButton());
    await tester.pump();

    verify(() => kit.requestMock(userId: 'IM077', email: 'a@b.com'))
        .called(1);
    expect(sent, isTrue);
  });

  testWidgets('shows the failure message in a snackbar', (tester) async {
    kit.stubRequest(const Left<Failure, Unit>(ServerFailure('not found')));
    await pumpPage(tester);

    await fillForm(tester);
    await tapVisible(tester, sendButton());
    await tester.pump();

    expect(find.text('not found'), findsOneWidget);
  });

  testWidgets('shows a spinner while sending', (tester) async {
    final completer = Completer<Either<Failure, Unit>>();
    when(() => kit.requestMock(
          userId: any(named: 'userId'),
          email: any(named: 'email'),
        )).thenAnswer((_) => completer.future);
    await pumpPage(tester);

    await fillForm(tester);
    await tapVisible(tester, sendButton());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(Right<Failure, Unit>(unit));
    await tester.pump();
  });
}