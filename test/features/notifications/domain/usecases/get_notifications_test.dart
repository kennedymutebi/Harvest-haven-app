import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/usecases/get_notifications.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockNotificationsRepository repo;
  late GetNotifications usecase;

  setUp(() {
    repo = MockNotificationsRepository();
    usecase = GetNotifications(repo);
  });

  test('delegates to NotificationsRepository.getNotifications', () async {
    when(() => repo.getNotifications())
        .thenAnswer((_) async => const Right(<AppNotification>[]));

    final result = await usecase();

    expect(
      result,
      const Right<Failure, List<AppNotification>>(<AppNotification>[]),
    );
    verify(() => repo.getNotifications()).called(1);
  });
}
