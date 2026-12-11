import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/pages/change_account_password_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetProfile getProfile;
  late MockUpdateAvatar updateAvatar;
  late MockChangeAccountPassword changeAccountPassword;

  setUp(() {
    getProfile = MockGetProfile();
    updateAvatar = MockUpdateAvatar();
    changeAccountPassword = MockChangeAccountPassword();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    VoidCallback? onChanged,
    Size physicalSize = const Size(1290, 2796),
  }) async {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final bloc = SettingsBloc(
      getProfile: getProfile,
      updateAvatar: updateAvatar,
      changeAccountPassword: changeAccountPassword,
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<SettingsBloc>.value(
            value: bloc,
            child: ChangeAccountPasswordPage(
              onChanged: onChanged ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
      'keeps submit disabled until valid, validates mismatch, and toggles visibility',
      (tester) async {
    await pumpPage(tester);

    AppButton submitWidget() => tester.widget<AppButton>(
          find.byKey(const Key('change_account_password_submit')),
        );

    // Disabled initially.
    expect(submitWidget().onPressed, isNull);

    // Password visibility toggle works on first field.
    final firstField = find.descendant(
      of: find.byKey(const Key('recent_password_field')),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(firstField).obscureText, isTrue);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('recent_password_field')),
        matching: find.byType(IconButton),
      ),
    );
    await tester.pump();
    expect(tester.widget<EditableText>(firstField).obscureText, isFalse);

    // Mismatching confirmation shows error and keeps button disabled.
    await tester.enterText(
      find.byKey(const Key('recent_password_field')),
      '123456',
    );
    await tester.enterText(
      find.byKey(const Key('new_password_field')),
      'newpass123',
    );
    await tester.enterText(
      find.byKey(const Key('confirm_password_field')),
      'mismatch',
    );
    await tester.pump();

    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(submitWidget().onPressed, isNull);

    // Fixing confirmation enables submit button.
    await tester.enterText(
      find.byKey(const Key('confirm_password_field')),
      'newpass123',
    );
    await tester.pump();

    expect(submitWidget().onPressed, isNotNull);
  });

  testWidgets('shows loading spinner and calls onChanged on success',
      (tester) async {
    final completer = Completer<Either<Failure, Unit>>();
    when(
      () => changeAccountPassword(
        currentPassword: '123456',
        newPassword: 'newpass123',
        confirmPassword: 'newpass123',
      ),
    ).thenAnswer((_) => completer.future);

    var changed = false;
    await pumpPage(tester, onChanged: () => changed = true);

    await tester.enterText(
      find.byKey(const Key('recent_password_field')),
      '123456',
    );
    await tester.enterText(
      find.byKey(const Key('new_password_field')),
      'newpass123',
    );
    await tester.enterText(
      find.byKey(const Key('confirm_password_field')),
      'newpass123',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('change_account_password_submit')));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(const Right(unit));
    await tester.pumpAndSettle();

    expect(changed, isTrue);
    expect(find.text('Password changed successfully'), findsOneWidget);
  });

  testWidgets('shows failure message in snackbar on error', (tester) async {
    when(
      () => changeAccountPassword(
        currentPassword: 'wrongpass',
        newPassword: 'newpass123',
        confirmPassword: 'newpass123',
      ),
    ).thenAnswer(
      (_) async => const Left(UnauthorizedFailure('Incorrect recent password')),
    );

    await pumpPage(tester);

    await tester.enterText(
      find.byKey(const Key('recent_password_field')),
      'wrongpass',
    );
    await tester.enterText(
      find.byKey(const Key('new_password_field')),
      'newpass123',
    );
    await tester.enterText(
      find.byKey(const Key('confirm_password_field')),
      'newpass123',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('change_account_password_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect recent password'), findsOneWidget);
  });

  testWidgets('renders cleanly on compact 360x640 Android viewport',
      (tester) async {
    await pumpPage(tester, physicalSize: const Size(1080, 1920));

    expect(find.text('Change password'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
