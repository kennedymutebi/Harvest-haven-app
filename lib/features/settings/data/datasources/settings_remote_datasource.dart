import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/features/settings/data/models/profile_model.dart';

abstract class SettingsRemoteDataSource {
  Future<ProfileModel> getProfile();
  Future<ProfileModel> updateAvatar(String avatarId);
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

/// Real API datasource placeholder for Settings & Profile.
///
/// PENDING BACKEND ENDPOINTS: Do not invent Django URLs. Once backend
/// contracts are confirmed, wrap `_dio.get` / `_dio.patch` / `_dio.post` with
/// `apiCall` and parse responses via `ProfileModel.fromJson`.
class SettingsRemoteDataSourceImpl implements SettingsRemoteDataSource {
  SettingsRemoteDataSourceImpl(this._dio);

  // Retained so switching to real Dio requests is a direct drop-in change.
  // ignore: unused_field
  final Dio _dio;

  @override
  Future<ProfileModel> getProfile() {
    throw UnimplementedError(
      'Profile API endpoint is not yet configured.',
    );
  }

  @override
  Future<ProfileModel> updateAvatar(String avatarId) {
    throw UnimplementedError(
      'Update avatar API endpoint is not yet configured.',
    );
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    throw UnimplementedError(
      'In-app change password API endpoint is not yet configured.',
    );
  }
}
