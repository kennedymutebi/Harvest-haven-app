import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/error/guard.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/storage/secure_storage.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/unread_count_cubit.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/profile_avatar_cubit.dart';
import 'package:harvest_haven_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';
import 'package:harvest_haven_mobile/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required SecureStore store,
    RealtimeService? realtimeService,
    UnreadCountCubit? unreadCountCubit,
    ProfileAvatarCubit? profileAvatarCubit,
  })  : _remote = remote,
        _store = store,
        _realtimeService = realtimeService,
        _unreadCountCubit = unreadCountCubit,
        _profileAvatarCubit = profileAvatarCubit;

  final AuthRemoteDataSource _remote;
  final SecureStore _store;
  final RealtimeService? _realtimeService;
  final UnreadCountCubit? _unreadCountCubit;
  final ProfileAvatarCubit? _profileAvatarCubit;

  @override
  Future<Either<Failure, User>> signIn({
    required String username,
    required String password,
  }) =>
      guardCall<User>(() async {
        final model =
            await _remote.signIn(username: username, password: password);
        await _store.saveToken(model.token);
        final refresh = model.refreshToken;
        if (refresh != null && refresh.isNotEmpty) {
          await _store.saveRefreshToken(refresh);
        }
        await _realtimeService?.start();
        await _unreadCountCubit?.refresh();
        await _profileAvatarCubit?.refresh();
        return model;
      });

  @override
  Future<Either<Failure, User>> signUp({
    required String username,
    required String userId,
    required String code,
    required String password,
  }) =>
      guardCall<User>(() async {
        final model = await _remote.signUp(
          username: username,
          userId: userId,
          code: code,
          password: password,
        );
        await _store.saveToken(model.token);
        final refresh = model.refreshToken;
        if (refresh != null && refresh.isNotEmpty) {
          await _store.saveRefreshToken(refresh);
        }
        await _realtimeService?.start();
        await _unreadCountCubit?.refresh();
        await _profileAvatarCubit?.refresh();
        return model;
      });

  @override
  Future<Either<Failure, Unit>> requestResetCode({
    required String userId,
    required String email,
  }) =>
      guardCall<Unit>(() async {
        await _remote.requestResetCode(userId: userId, email: email);
        return unit;
      });

  @override
  Future<Either<Failure, String>> verifyResetCode({
    required String userId,
    required String code,
  }) =>
      guardCall<String>(
        () => _remote.verifyResetCode(userId: userId, code: code),
      );

  @override
  Future<Either<Failure, Unit>> changePassword({
    required String resetToken,
    required String newPassword,
  }) =>
      guardCall<Unit>(() async {
        await _remote.changePassword(
          resetToken: resetToken,
          newPassword: newPassword,
        );
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> logout() async {
    final refresh = await _store.readRefreshToken();
    try {
      await _remote.logout(refreshToken: refresh);
    } catch (_) {
      // Always clear local credentials even if the network logout call fails.
    } finally {
      await _realtimeService?.stop();
      _unreadCountCubit?.reset();
      _profileAvatarCubit?.reset();
      await _store.clear();
    }
    return const Right(unit);
  }
}
