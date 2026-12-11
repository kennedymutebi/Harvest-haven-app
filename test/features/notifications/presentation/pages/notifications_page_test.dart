import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/empty_view.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetNotifications getNotifications;

  const sampleItems = [
    AppNotification(
      id: 'n-1',
      category: NotificationCategory.saving,
      title: 'Saving',
      body: 'Thanks for working with us.',
      dateLabel: 'Today',
      isRead: false,
    ),
    AppNotification(
      id: 'n-2',
      category: NotificationCategory.alert,
      title: 'Alert',
      body: 'Please keep your savings up to date.',
      dateLabel: '11/10',
      isRead: false,
    ),
  ];

  setUp(() => getNotifications = MockGetNotifications());

  Future<void> pumpPage(
    WidgetTester tester, {
    ValueChanged<AppNotification>? onNotificationTap,
    Size physicalSize = const Size(1290, 2796),
  }) async {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final bloc = NotificationsBloc(getNotifications: getNotifications);
    addTearDown(bloc.close);
    bloc.add(const NotificationsRequested());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocProvider<NotificationsBloc>.value(
            value: bloc,
            child: NotificationsPage(onNotificationTap: onNotificationTap),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders category cards, marks read on tap, and invokes callback',
      (tester) async {
    when(() => getNotifications())
        .thenAnswer((_) async => const Right(sampleItems));
    AppNotification? tapped;
    await pumpPage(tester, onNotificationTap: (n) => tapped = n);

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Saving'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.byKey(const Key('notification_unread_n-1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('notification_tile_n-1')));
    await tester.pump();

    expect(tapped?.id, 'n-1');
    expect(find.byKey(const Key('notification_unread_n-1')), findsNothing);
  });

  testWidgets('shows ErrorView and EmptyView states cleanly', (tester) async {
    when(() => getNotifications())
        .thenAnswer((_) async => const Left(NetworkFailure()));
    await pumpPage(tester);

    expect(find.byType(ErrorView), findsOneWidget);

    when(() => getNotifications())
        .thenAnswer((_) async => const Right(<AppNotification>[]));
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.byType(EmptyView), findsOneWidget);
  });

  testWidgets('renders cleanly on compact 360x640 Android viewport',
      (tester) async {
    when(() => getNotifications())
        .thenAnswer((_) async => const Right(sampleItems));
    await pumpPage(tester, physicalSize: const Size(1080, 1920));

    expect(find.text('Saving'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
