import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/profile_avatar_cubit.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetProfile getProfile;
  late MockUpdateAvatar updateAvatar;
  late MockUploadProfilePhoto uploadProfilePhoto;
  late MockChangeAccountPassword changeAccountPassword;
  late ProfileAvatarCubit avatarCubit;

  const profile = Profile(
    customerId: 'AMT0989',
    fullName: 'Mutebi Kennedy',
    avatarId: 'preset_green',
  );
  const updatedProfile = Profile(
    customerId: 'AMT0989',
    fullName: 'Mutebi Kennedy',
    avatarId: 'preset_teal',
  );

  setUp(() {
    getProfile = MockGetProfile();
    updateAvatar = MockUpdateAvatar();
    uploadProfilePhoto = MockUploadProfilePhoto();
    changeAccountPassword = MockChangeAccountPassword();
    avatarCubit = ProfileAvatarCubit(getProfile: getProfile);
  });

  tearDown(() async {
    await avatarCubit.close();
  });

  SettingsBloc buildBloc() => SettingsBloc(
        getProfile: getProfile,
        updateAvatar: updateAvatar,
        uploadProfilePhoto: uploadProfilePhoto,
        changeAccountPassword: changeAccountPassword,
        profileAvatarCubit: avatarCubit,
      );

  blocTest<SettingsBloc, SettingsState>(
    'SettingsRequested emits [loading, success] with profile',
    build: () {
      when(() => getProfile()).thenAnswer((_) async => const Right(profile));
      return buildBloc();
    },
    act: (b) => b.add(const SettingsRequested()),
    expect: () => const [
      SettingsState(status: ViewStatus.loading),
      SettingsState(status: ViewStatus.success, profile: profile),
    ],
  );

  blocTest<SettingsBloc, SettingsState>(
    'AvatarUpdateRequested updates profile avatar on success',
    build: () {
      when(() => updateAvatar('preset_teal'))
          .thenAnswer((_) async => const Right(updatedProfile));
      return buildBloc();
    },
    seed: () => const SettingsState(
      status: ViewStatus.success,
      profile: profile,
    ),
    act: (b) => b.add(const AvatarUpdateRequested('preset_teal')),
    expect: () => const [
      SettingsState(
        status: ViewStatus.success,
        profile: profile,
        avatarStatus: ViewStatus.loading,
      ),
      SettingsState(
        status: ViewStatus.success,
        profile: updatedProfile,
        avatarStatus: ViewStatus.success,
        message: 'Profile avatar updated',
      ),
    ],
  );

  blocTest<SettingsBloc, SettingsState>(
    'AccountPasswordChangeRequested emits [loading, success] on success',
    build: () {
      when(
        () => changeAccountPassword(
          currentPassword: 'oldpassword',
          newPassword: 'newpassword',
          confirmPassword: 'newpassword',
        ),
      ).thenAnswer((_) async => const Right(unit));
      return buildBloc();
    },
    act: (b) => b.add(
      const AccountPasswordChangeRequested(
        currentPassword: 'oldpassword',
        newPassword: 'newpassword',
        confirmPassword: 'newpassword',
      ),
    ),
    expect: () => const [
      SettingsState(passwordStatus: ViewStatus.loading),
      SettingsState(
        passwordStatus: ViewStatus.success,
        message: 'Password changed successfully',
      ),
    ],
  );

  blocTest<SettingsBloc, SettingsState>(
    'AccountPasswordChangeRequested emits failure message on error',
    build: () {
      when(
        () => changeAccountPassword(
          currentPassword: 'wrong',
          newPassword: 'newpassword',
          confirmPassword: 'newpassword',
        ),
      ).thenAnswer(
        (_) async => const Left(UnauthorizedFailure('Incorrect password')),
      );
      return buildBloc();
    },
    act: (b) => b.add(
      const AccountPasswordChangeRequested(
        currentPassword: 'wrong',
        newPassword: 'newpassword',
        confirmPassword: 'newpassword',
      ),
    ),
    expect: () => const [
      SettingsState(passwordStatus: ViewStatus.loading),
      SettingsState(
        passwordStatus: ViewStatus.failure,
        message: 'Incorrect password',
      ),
    ],
  );

  blocTest<SettingsBloc, SettingsState>(
    'AvatarPhotoUploadRequested uploads photo and syncs ProfileAvatarCubit',
    build: () {
      const uploaded = Profile(
        customerId: 'AMT0989',
        fullName: 'Mutebi Kennedy',
        avatarId: 'https://example.invalid/media/profile_pictures/u1.webp',
      );
      when(
        () => uploadProfilePhoto(
          bytes: const [1, 2, 3],
          filename: 'photo.jpg',
        ),
      ).thenAnswer((_) async => const Right(uploaded));
      return buildBloc();
    },
    seed: () => const SettingsState(
      status: ViewStatus.success,
      profile: profile,
    ),
    act: (b) => b.add(
      const AvatarPhotoUploadRequested(
        bytes: [1, 2, 3],
        filename: 'photo.jpg',
      ),
    ),
    verify: (b) {
      expect(b.state.avatarStatus, ViewStatus.success);
      expect(
        b.state.profile?.avatarId,
        'https://example.invalid/media/profile_pictures/u1.webp',
      );
      expect(
        avatarCubit.state.avatarId,
        'https://example.invalid/media/profile_pictures/u1.webp',
      );
    },
  );
}
