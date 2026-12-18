import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/network/api_call.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signIn({
    required String username,
    required String password,
  });

  Future<UserModel> signUp({
    required String username,
    required String userId,
    required String code,
    required String password,
  });

  Future<void> requestResetCode({
    required String userId,
    required String email,
  });

  Future<String> verifyResetCode({
    required String userId,
    required String code,
  });

  Future<void> changePassword({
    required String resetToken,
    required String newPassword,
  });

  Future<void> logout({String? refreshToken});
}

/// Real Django REST API calls under `BASE_URL` (`/api/mobile`).
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<UserModel> signIn({
    required String username,
    required String password,
  }) =>
      apiCall(() async {
        final res = await _dio.post<dynamic>(
          '/auth/login/',
          data: {'username': username, 'password': password},
        );
        return UserModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<UserModel> signUp({
    required String username,
    required String userId,
    required String code,
    required String password,
  }) =>
      apiCall(() async {
        final res = await _dio.post<dynamic>(
          '/auth/register/',
          data: {
            'username': username,
            'user_id': userId,
            'code': code,
            'password': password,
          },
        );
        return UserModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<void> requestResetCode({
    required String userId,
    required String email,
  }) =>
      apiCall(() async {
        await _dio.post<dynamic>(
          '/auth/forgot-password/',
          data: {
            'user_id': userId,
            if (email.trim().isNotEmpty) 'email': email.trim(),
          },
        );
      });

  @override
  Future<String> verifyResetCode({
    required String userId,
    required String code,
  }) =>
      apiCall(() async {
        final res = await _dio.post<dynamic>(
          '/auth/verify-code/',
          data: {'user_id': userId, 'code': code},
        );
        final data = JsonParsers.asMap(res.data);
        return JsonParsers.parseString(data['reset_token']);
      });

  @override
  Future<void> changePassword({
    required String resetToken,
    required String newPassword,
  }) =>
      apiCall(() async {
        await _dio.post<dynamic>(
          '/auth/reset-password/',
          data: {'reset_token': resetToken, 'password': newPassword},
        );
      });

  @override
  Future<void> logout({String? refreshToken}) => apiCall(() async {
        await _dio.post<dynamic>(
          '/auth/logout/',
          data: {
            if (refreshToken != null && refreshToken.isNotEmpty)
              'refresh': refreshToken,
          },
        );
      });
}
