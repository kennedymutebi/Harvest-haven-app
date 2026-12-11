import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/repositories/notifications_repository.dart';

class GetNotifications {
  GetNotifications(this._repository);
  final NotificationsRepository _repository;

  Future<Either<Failure, List<AppNotification>>> call() =>
      _repository.getNotifications();
}
