import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/repositories/notifications_repository.dart';

class MarkAllNotificationsRead {
  MarkAllNotificationsRead(this._repo);

  final NotificationsRepository _repo;

  Future<Either<Failure, Unit>> call() => _repo.markAllAsRead();
}
