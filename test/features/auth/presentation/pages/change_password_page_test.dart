import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/change_password_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/forgot_password_kit.dart';

void main() {
  late ForgotKit kit;

  setUp(() => kit = ForgotKit());

  Future<void> pumpPage(WidgetTester tester, {VoidCallback? onChanged}) async {
    await kit.reachCodeVerified();
    await kit.pump(
        tester, ChangePasswordPage(onChanged: onChanged ?? () {}));
  }

  Future<void> fillForm(WidgetTester tester,
      {String password = '123456', String confirm = '123456'}) async {
    await tester.enterText(find.byType(TextFormField).at(0), password);
    await tester.enterText(find.byType(TextFormField).at(1), confirm);
  }

  Finder submitButton() => find.widgetWithText(AppButton, 'Change Password');

  void verifyChangeNeverCalled() => verifyNever(() => kit.changeMock(
        resetToken: any(named: 'resetToken'),
        newPassword: any(named: 'newPassword'),
        confirmPassword: any(named: 'confirmPassword'),
      ));

  testWidgets('shows both password fields', (tester) async {
    await pumpPage(tester);

    expect(find.text('Type your new password'), findsOneWidget);
    expect(find.text('Confirm password'), findsNWidgets(2));
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('shows an error when empty', (tester) async {
    await pumpPage(tester);

    await tapVisible(tester, submitButton());

    expect(find.text('Enter a new password'), findsOneWidget);
    verifyChangeNeverCalled();
  });

  testWidgets('rejects a short password', (tester) async {
    await pumpPage(tester);

    await fillForm(tester, password: '123', confirm: '123');
    await tapVisible(tester, submitButton());

    expect(find.text('Password must be at least 6 characters'),
        findsOneWidget);
    verifyChangeNeverCalled();
  });

  testWidgets('rejects mismatching passwords', (tester) async {
    await pumpPage(tester);

    await fillForm(tester, confirm: '654321');
    await tapVisible(tester, submitButton());

    expect(find.text('Passwords do not match'), findsOneWidget);
    verifyChangeNeverCalled();
  });

  testWidgets('changes the password with the stored token and calls onChanged',
      (tester) async {
    kit.stubChange(Right<Failure, Unit>(unit));
    var changed = false;
    await pumpPage(tester, onChanged: () => changed = true);

    await fillForm(tester);
    await tapVisible(tester, submitButton());
    await tester.pump();

    verify(() => kit.changeMock(
          resetToken: 'tok',
          newPassword: '123456',
          confirmPassword: '123456',
        )).called(1);
    expect(changed, isTrue);
  });

  testWidgets('shows the failure message in a snackbar', (tester) async {
    kit.stubChange(const Left<Failure, Unit>(ServerFailure('token expired')));
    await pumpPage(tester);

    await fillForm(tester);
    await tapVisible(tester, submitButton());
    await tester.pump();

    expect(find.text('token expired'), findsOneWidget);
  });
}