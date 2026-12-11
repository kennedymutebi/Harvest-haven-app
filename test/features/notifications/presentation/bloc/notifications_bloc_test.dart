import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetNotifications getNotifications;

  const n1 = AppNotification(
    id: 'n-1',
    category: NotificationCategory.saving,
    title: 'Saving',
    body: 'Thanks for working with us.',
    dateLabel: 'Today',
    isRead: false,
  );

  setUp(() => getNotifications = MockGetNotifications());

  blocTest<NotificationsBloc, NotificationsState>(
    'NotificationsRequested emits [loading, success] with items',
    build: () {
      when(() => getNotifications())
          .thenAnswer((_) async => const Right([n1]));
      return NotificationsBloc(getNotifications: getNotifications);
    },
    act: (b) => b.add(const NotificationsRequested()),
    expect: () => const [
      NotificationsState(status: ViewStatus.loading),
      NotificationsState(status: ViewStatus.success, items: [n1]),
    ],
  );

  blocTest<NotificationsBloc, NotificationsState>(
    'NotificationReadMarked marks matching notification as read',
    build: () => NotificationsBloc(getNotifications: getNotifications),
    seed: () => const NotificationsState(
      status: ViewStatus.success,
      items: [n1],
    ),
    act: (b) => b.add(const NotificationReadMarked('n-1')),
    verify: (b) {
      expect(b.state.unreadCount, 0);
      expect(b.state.items!.first.isRead, isTrue);
    },
  );

  blocTest<NotificationsBloc, NotificationsState>(
    'NotificationsRequested emits failure on error',
    build: () {
      when(() => getNotifications())
          .thenAnswer((_) async => const Left(ServerFailure('API pending')));
      return NotificationsBloc(getNotifications: getNotifications);
    },
    act: (b) => b.add(const NotificationsRequested()),
    expect: () => const [
      NotificationsState(status: ViewStatus.loading),
      NotificationsState(status: ViewStatus.failure, message: 'API pending'),
    ],
  );
}
