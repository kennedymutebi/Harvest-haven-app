import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/auth/data/models/user_model.dart';

/// Hard-coded data so the app runs without a backend (`USE_FAKE_API=true`).
class AuthFakeDataSource implements AuthRemoteDataSource {
  AuthFakeDataSource({this.delay = const Duration(milliseconds: 800)});
  final Duration delay;

  static const _validUserIds = {'IM077', 'AMT0989'};
  static const validCode = '8422';

  @override
  Future<UserModel> signIn({
    required String username,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    if (username.trim().toLowerCase() == 'kennedy' && password == '123456') {
      return const UserModel(
        id: 'AMT0989',
        username: 'kennedy',
        fullName: 'Mutebi Kennedy',
        token: 'fake-token',
        refreshToken: 'fake-refresh-token',
        membershipId: 'AMT0989',
      );
    }
    throw const UnauthorizedException();
  }

  @override
  Future<UserModel> signUp({
    required String username,
    required String userId,
    required String code,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    if (code.trim().isEmpty) {
      throw const ServerException('Invalid or expired activation code.');
    }
    if (_validUserIds.contains(userId.trim().toUpperCase())) {
      return UserModel(
        id: userId.trim().toUpperCase(),
        username: username,
        fullName: username,
        token: 'fake-token',
        refreshToken: 'fake-refresh-token',
        membershipId: userId.trim().toUpperCase(),
      );
    }
    throw const ServerException(
        'Username or user ID not found. Please check with your admin.');
  }

  @override
  Future<void> requestResetCode({
    required String userId,
    required String email,
  }) async {
    await Future<void>.delayed(delay);
    if (!_validUserIds.contains(userId.trim().toUpperCase())) {
      throw const ServerException(
          'User ID not found. Please check with your admin.');
    }
  }

  @override
  Future<String> verifyResetCode({
    required String userId,
    required String code,
  }) async {
    await Future<void>.delayed(delay);
    if (code.trim() != validCode) {
      throw const ServerException('Invalid or expired code');
    }
    return 'fake-reset-token';
  }

  @override
  Future<void> changePassword({
    required String resetToken,
    required String newPassword,
  }) async {
    await Future<void>.delayed(delay);
  }

  @override
  Future<void> logout({String? refreshToken}) async {
    await Future<void>.delayed(delay);
  }
}
