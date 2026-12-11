import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/notifications/data/models/app_notification_model.dart';
import 'package:harvest_haven_mobile/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockNotificationsRemoteDataSource remote;
  late NotificationsRepositoryImpl repo;

  const sampleItems = [
    AppNotificationModel(
      id: 'n-1',
      category: NotificationCategory.saving,
      title: 'Saving',
      body: 'Thanks for working with us.',
      dateLabel: 'Today',
    ),
  ];

  setUp(() {
    remote = MockNotificationsRemoteDataSource();
    repo = NotificationsRepositoryImpl(remote: remote);
  });

  test('getNotifications returns list on success', () async {
    when(() => remote.getNotifications()).thenAnswer((_) async => sampleItems);

    final result = await repo.getNotifications();

    expect(result, const Right<Failure, List<AppNotification>>(sampleItems));
  });

  test('getNotifications maps UnimplementedError to ServerFailure', () async {
    when(() => remote.getNotifications())
        .thenThrow(UnimplementedError('pending notifications endpoint'));

    final result = await repo.getNotifications();

    expect(
      result,
      const Left<Failure, List<AppNotification>>(
        ServerFailure('pending notifications endpoint'),
      ),
    );
  });

  test('getNotifications maps NetworkException to NetworkFailure', () async {
    when(() => remote.getNotifications()).thenThrow(const NetworkException());

    final result = await repo.getNotifications();

    expect(
      result,
      const Left<Failure, List<AppNotification>>(NetworkFailure()),
    );
  });
}
