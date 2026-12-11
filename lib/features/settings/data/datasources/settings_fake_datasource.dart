import 'package:harvest_haven_mobile/features/settings/data/datasources/settings_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/settings/data/models/profile_model.dart';

/// DEVELOPMENT SAMPLE DATA — used only when `Env.useFakeApi == true`.
/// Profile values mirror Figma `Setting #1.png`.
///
/// NOTE: Password change and avatar updates here are local development
/// simulations only and are NOT connected to the live Django backend.
class SettingsFakeDataSource implements SettingsRemoteDataSource {
  SettingsFakeDataSource({this.delay = const Duration(milliseconds: 400)});
  final Duration delay;

  ProfileModel _profile = const ProfileModel(
    customerId: 'AMT0989',
    fullName: 'Mutebi Kennedy',
    avatarId: 'preset_green',
    language: 'English',
  );

  @override
  Future<ProfileModel> getProfile() async {
    await Future<void>.delayed(delay);
    return _profile;
  }

  @override
  Future<ProfileModel> updateAvatar(String avatarId) async {
    await Future<void>.delayed(delay);
    _profile = ProfileModel(
      customerId: _profile.customerId,
      fullName: _profile.fullName,
      avatarId: avatarId,
      language: _profile.language,
    );
    return _profile;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await Future<void>.delayed(delay);
  }
}
