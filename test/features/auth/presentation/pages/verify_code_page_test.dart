import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/verify_code_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/forgot_password_kit.dart';

void main() {
  late ForgotKit kit;

  setUp(() => kit = ForgotKit());

  Future<void> pumpPage(
    WidgetTester tester, {
    VoidCallback? onVerified,
    VoidCallback? onChangeContact,
  }) async {
    await kit.reachCodeSent();
    await kit.pump(
      tester,
      VerifyCodePage(
        onVerified: onVerified ?? () {},
        onChangeContact: onChangeContact ?? () {},
      ),
    );
  }

  Finder changeButton() => find.widgetWithText(AppButton, 'Change Password');

  testWidgets('shows the email the code was sent to', (tester) async {
    await pumpPage(tester);

    expect(find.text('Type a code'), findsOneWidget);
    expect(find.text('a@b.com'), findsOneWidget);
    expect(find.textContaining('10 minutes'), findsOneWidget);
  });

  testWidgets('rejects an incomplete code without calling verify',
      (tester) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(TextFormField), '84');
    await tapVisible(tester, changeButton());

    expect(find.text('Enter the 4-digit code'), findsOneWidget);
    verifyNever(() => kit.verifyMock(
        userId: any(named: 'userId'), code: any(named: 'code')));
  });

  testWidgets('verifies the code and calls onVerified', (tester) async {
    kit.stubVerify(const Right<Failure, String>('tok'));
    var verified = false;
    await pumpPage(tester, onVerified: () => verified = true);

    await tester.enterText(find.byType(TextFormField), '8422');
    await tapVisible(tester, changeButton());
    await tester.pump();

    verify(() => kit.verifyMock(userId: 'IM077', code: '8422')).called(1);
    expect(verified, isTrue);
  });

  testWidgets('shows the failure message for a wrong code', (tester) async {
    kit.stubVerify(
        const Left<Failure, String>(ServerFailure('Invalid or expired code')));
    await pumpPage(tester);

    await tester.enterText(find.byType(TextFormField), '0000');
    await tapVisible(tester, changeButton());
    await tester.pump();

    expect(find.text('Invalid or expired code'), findsOneWidget);
  });

  testWidgets('Resend asks for a new code and shows a notice',
      (tester) async {
    await pumpPage(tester);

    await tapVisible(tester, find.widgetWithText(AppButton, 'Resend'));
    await tester.pump();

    // once in setup, once for the resend
    verify(() => kit.requestMock(
          userId: any(named: 'userId'),
          email: any(named: 'email'),
        )).called(2);
    expect(find.text('A new code has been sent'), findsOneWidget);
  });

  testWidgets('"Change your phone number" calls onChangeContact',
      (tester) async {
    var tapped = false;
    await pumpPage(tester, onChangeContact: () => tapped = true);

    await tapVisible(tester, find.text('Change your phone number'));

    expect(tapped, isTrue);
  });
}