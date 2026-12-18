import 'package:harvest_haven_mobile/features/settings/data/datasources/settings_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/settings/data/models/profile_model.dart';

/// DEVELOPMENT SAMPLE DATA — used only when `Env.useFakeApi == true`.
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
  Future<ProfileModel> uploadProfilePhoto({
    required List<int> bytes,
    required String filename,
  }) async {
    await Future<void>.delayed(delay);
    _profile = ProfileModel(
      customerId: _profile.customerId,
      fullName: _profile.fullName,
      avatarId: 'https://example.invalid/media/profile_pictures/$filename',
      language: _profile.language,
    );
    return _profile;
  }

  @override
  Future<ProfileModel> updateLanguage(String language) async {
    await Future<void>.delayed(delay);
    _profile = ProfileModel(
      customerId: _profile.customerId,
      fullName: _profile.fullName,
      avatarId: _profile.avatarId,
      language: language,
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
