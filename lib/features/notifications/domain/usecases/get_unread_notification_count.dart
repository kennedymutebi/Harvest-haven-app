import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/repositories/notifications_repository.dart';

class GetUnreadNotificationCount {
  GetUnreadNotificationCount(this._repo);

  final NotificationsRepository _repo;

  Future<Either<Failure, int>> call() => _repo.getUnreadCount();
}
