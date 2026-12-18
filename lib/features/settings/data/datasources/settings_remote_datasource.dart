import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/network/api_call.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/settings/data/models/profile_model.dart';

abstract class SettingsRemoteDataSource {
  Future<ProfileModel> getProfile();
  Future<ProfileModel> updateAvatar(String avatarId);
  Future<ProfileModel> uploadProfilePhoto({
    required List<int> bytes,
    required String filename,
  });
  Future<ProfileModel> updateLanguage(String language);
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

/// Real Django REST API calls for Profile & Settings under `/api/mobile`.
class SettingsRemoteDataSourceImpl implements SettingsRemoteDataSource {
  SettingsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<ProfileModel> getProfile() => apiCall(() async {
        final res = await _dio.get<dynamic>('/profile/');
        return ProfileModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<ProfileModel> updateAvatar(String avatarId) => apiCall(() async {
        final res = await _dio.patch<dynamic>(
          '/profile/',
          data: {'avatar_id': avatarId},
        );
        return ProfileModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<ProfileModel> uploadProfilePhoto({
    required List<int> bytes,
    required String filename,
  }) =>
      apiCall(() async {
        final formData = FormData.fromMap({
          'photo': MultipartFile.fromBytes(bytes, filename: filename),
        });
        final res = await _dio.post<dynamic>(
          '/profile/photo/',
          data: formData,
        );
        return ProfileModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<ProfileModel> updateLanguage(String language) => apiCall(() async {
        final res = await _dio.patch<dynamic>(
          '/profile/',
          data: {'language': language},
        );
        return ProfileModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      apiCall(() async {
        await _dio.post<dynamic>(
          '/auth/change-password/',
          data: {
            'current_password': currentPassword,
            'new_password': newPassword,
            'confirm_password': newPassword,
          },
        );
      });
}
