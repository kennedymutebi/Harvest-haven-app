import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/error/guard.dart';
import 'package:harvest_haven_mobile/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/repositories/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl({required NotificationsRemoteDataSource remote})
      : _remote = remote;

  final NotificationsRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications() =>
      _guarded(() => _remote.getNotifications());

  @override
  Future<Either<Failure, int>> getUnreadCount() =>
      _guarded(() => _remote.getUnreadCount());

  @override
  Future<Either<Failure, AppNotification>> markAsRead(String notificationId) =>
      _guarded(() => _remote.markAsRead(notificationId));

  @override
  Future<Either<Failure, Unit>> markAllAsRead() => _guarded<Unit>(() async {
        await _remote.markAllAsRead();
        return unit;
      });

  Future<Either<Failure, T>> _guarded<T>(Future<T> Function() call) async {
    try {
      return await guardCall<T>(call);
    } on UnimplementedError catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Notifications API endpoint is not yet configured.',
        ),
      );
    }
  }
}
