import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/avatar_bell_header.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/profile_avatar_cubit.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/widgets/profile_avatar_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetProfile getProfile;
  late MockUpdateAvatar updateAvatar;
  late MockUploadProfilePhoto uploadProfilePhoto;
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
    uploadProfilePhoto = MockUploadProfilePhoto();
    changeAccountPassword = MockChangeAccountPassword();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    VoidCallback? onChangePassword,
    ProfilePhotoPickerFn? onPickPhoto,
    ProfileAvatarCubit? avatarCubit,
    Size physicalSize = const Size(1290, 2796),
  }) async {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final bloc = SettingsBloc(
      getProfile: getProfile,
      updateAvatar: updateAvatar,
      uploadProfilePhoto: uploadProfilePhoto,
      changeAccountPassword: changeAccountPassword,
      profileAvatarCubit: avatarCubit,
    );
    addTearDown(bloc.close);
    bloc.add(const SettingsRequested());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<SettingsBloc>.value(
            value: bloc,
            child: SettingsPage(
              onChangePassword: onChangePassword ?? () {},
              onPickPhoto: onPickPhoto,
            ),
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

  testWidgets('gallery photo upload updates settings avatar and header avatar',
      (tester) async {
    const uploadedUrl = 'https://example.invalid/media/profile_pictures/a1.webp';
    final avatarCubit = ProfileAvatarCubit(getProfile: getProfile);
    addTearDown(avatarCubit.close);

    when(() => getProfile())
        .thenAnswer((_) async => const Right(sampleProfile));
    when(
      () => uploadProfilePhoto(
        bytes: const [1, 2, 3, 4],
        filename: 'portrait.jpg',
      ),
    ).thenAnswer(
      (_) async => Right(sampleProfile.copyWith(avatarId: uploadedUrl)),
    );

    ImageSource? chosenSource;
    await pumpPage(
      tester,
      avatarCubit: avatarCubit,
      onPickPhoto: (source) async {
        chosenSource = source;
        return (bytes: const [1, 2, 3, 4], filename: 'portrait.jpg');
      },
    );

    await tester.tap(find.byKey(const Key('avatar_edit_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('avatar_pick_camera')), findsOneWidget);
    expect(find.byKey(const Key('avatar_pick_gallery')), findsOneWidget);

    await tester.tap(find.byKey(const Key('avatar_pick_gallery')));
    await tester.pumpAndSettle();

    expect(chosenSource, ImageSource.gallery);
    verify(
      () => uploadProfilePhoto(
        bytes: const [1, 2, 3, 4],
        filename: 'portrait.jpg',
      ),
    ).called(1);
    expect(find.text('Profile photo updated'), findsOneWidget);
    expect(
      find.byKey(const Key('profile_avatar_network_image')),
      findsOneWidget,
    );
    expect(avatarCubit.state.avatarId, uploadedUrl);

    // Verify AvatarBellHeader displays the uploaded photo URL from ProfileAvatarCubit
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<ProfileAvatarCubit>.value(
            value: avatarCubit,
            child: const AvatarBellHeader(),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.byKey(const Key('header_avatar_network_image')),
      findsOneWidget,
    );
  });
}
