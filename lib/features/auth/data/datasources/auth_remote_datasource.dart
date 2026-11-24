import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signIn({
    required String username,
    required String password,
  });

  Future<UserModel> signUp({
    required String username,
    required String userId,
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
}

/// Real API calls. Endpoints and bodies are ASSUMED until the API exists.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<UserModel> signIn({
    required String username,
    required String password,
  }) async =>
      UserModel.fromJson(await _send(
          '/auth/login', {'username': username, 'password': password}));

  @override
  Future<UserModel> signUp({
    required String username,
    required String userId,
    required String password,
  }) async =>
      UserModel.fromJson(await _send('/auth/register', {
        'username': username,
        'user_id': userId,
        'password': password,
      }));

  @override
  Future<void> requestResetCode({
    required String userId,
    required String email,
  }) async {
    await _send('/auth/forgot-password', {'user_id': userId, 'email': email});
  }

  /// ASSUMED response: { "reset_token": "..." }
  @override
  Future<String> verifyResetCode({
    required String userId,
    required String code,
  }) async {
    final data =
        await _send('/auth/verify-code', {'user_id': userId, 'code': code});
    return data['reset_token'] as String;
  }

  @override
  Future<void> changePassword({
    required String resetToken,
    required String newPassword,
  }) async {
    await _send('/auth/reset-password',
        {'reset_token': resetToken, 'password': newPassword});
  }

  Future<Map<String, dynamic>> _send(
      String path, Map<String, dynamic> body) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(path, data: body);
      return res.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) throw const UnauthorizedException();
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        throw const NetworkException();
      }
      throw const ServerException();
    }
  }
}