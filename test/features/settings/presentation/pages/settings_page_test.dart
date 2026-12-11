import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/widgets/profile_avatar_picker.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetProfile getProfile;
  late MockUpdateAvatar updateAvatar;
  late MockChangeAccountPassword changeAccountPassword;

  const sampleProfile = Profile(
    customerId: 'AMT0989',
    fullName: 'Mutebi Kennedy',
    avatarId: 'preset_green',
    language: 'English',
  );

  setUp(() {
    getProfile = MockGetProfile();
    updateAvatar = MockUpdateAvatar();
    changeAccountPassword = MockChangeAccountPassword();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    VoidCallback? onChangePassword,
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
    bloc.add(const SettingsRequested());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<SettingsBloc>.value(
            value: bloc,
            child: SettingsPage(onChangePassword: onChangePassword ?? () {}),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders profile info, menu rows, and navigates on Password tap',
      (tester) async {
    when(() => getProfile())
        .thenAnswer((_) async => const Right(sampleProfile));
    var openedPassword = false;
    await pumpPage(tester, onChangePassword: () => openedPassword = true);

    expect(find.text('Settings'), findsOneWidget);
    expect(find.byType(ProfileAvatarPicker), findsOneWidget);
    expect(find.text('Mutebi Kennedy'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Languages'), findsOneWidget);
    expect(find.text('App information'), findsOneWidget);
    expect(find.text('Customer ID'), findsOneWidget);
    expect(find.text('AMT0989'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings_password_tile')));
    expect(openedPassword, isTrue);
  });

  testWidgets('avatar picker updates avatar and language sheet updates label',
      (tester) async {
    when(() => getProfile())
        .thenAnswer((_) async => const Right(sampleProfile));
    when(() => updateAvatar('preset_teal')).thenAnswer(
      (_) async => Right(sampleProfile.copyWith(avatarId: 'preset_teal')),
    );

    await pumpPage(tester);

    await tester.tap(find.byKey(const Key('avatar_edit_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('avatar_preset_preset_teal')));
    await tester.pumpAndSettle();

    verify(() => updateAvatar('preset_teal')).called(1);
    expect(find.text('Profile avatar updated'), findsOneWidget);

    // Language sheet switches to Luganda.
    await tester.tap(find.byKey(const Key('settings_languages_tile')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('language_option_Luganda')));
    await tester.pumpAndSettle();

    expect(find.text('Luganda'), findsOneWidget);
  });

  testWidgets('shows ErrorView on load failure and retries cleanly',
      (tester) async {
    when(() => getProfile())
        .thenAnswer((_) async => const Left(NetworkFailure()));
    await pumpPage(tester);

    expect(find.byType(ErrorView), findsOneWidget);
    when(() => getProfile())
        .thenAnswer((_) async => const Right(sampleProfile));

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Mutebi Kennedy'), findsOneWidget);
  });

  testWidgets('renders cleanly on compact 360x640 Android viewport',
      (tester) async {
    when(() => getProfile())
        .thenAnswer((_) async => const Right(sampleProfile));
    await pumpPage(tester, physicalSize: const Size(1080, 1920));

    expect(find.text('AMT0989'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
