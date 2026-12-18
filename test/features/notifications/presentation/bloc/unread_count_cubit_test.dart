import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_event.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/storage/secure_storage.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/avatar_bell_header.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:harvest_haven_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/unread_count_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

class _StubStore extends SecureStore {
  @override
  Future<String?> readToken() async => 'tok';
}

void main() {
  late RealtimeService realtime;
  late MockGetUnreadNotificationCount mockGetUnread;

  setUp(() {
    realtime = RealtimeService(store: _StubStore(), enabled: false);
    mockGetUnread = MockGetUnreadNotificationCount();
  });

  tearDown(() async {
    await realtime.dispose();
  });

  group('UnreadCountCubit & live notification badge sync', () {
    test('loads real backend count, increments on notification_created, decreases on read', () async {
      when(() => mockGetUnread()).thenAnswer((_) async => const Right(3));

      final cubit = UnreadCountCubit(
        getUnreadCount: mockGetUnread,
        realtimeService: realtime,
      );

      expect(cubit.state, isNull);
      await cubit.refresh();
      expect(cubit.state, 3);

      // Incoming notification bumps badge to 4
      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.notificationCreated,
          data: {'id': '101', 'unread_count': 4},
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(cubit.state, 4);

      // Marking one read drops badge to 3
      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.notificationRead,
          data: {'id': '101', 'unread_count': 3},
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(cubit.state, 3);

      // Mark all read zeroes badge
      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.notificationRead,
          data: {'all': true, 'unread_count': 0},
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(cubit.state, 0);

      await cubit.close();
    });

    test('NotificationsBloc decrements shared UnreadCountCubit when marking read and read-all', () async {
      final mockGetNotifs = MockGetNotifications();
      final mockMarkRead = MockMarkNotificationRead();
      final mockMarkAll = MockMarkAllNotificationsRead();

      const items = [
        AppNotification(
          id: 'n1',
          category: NotificationCategory.alert,
          title: 'New Support Reply',
          body: 'Support replied: Hi!',
          dateLabel: 'Today',
          isRead: false,
        ),
        AppNotification(
          id: 'n2',
          category: NotificationCategory.saving,
          title: 'Saving Recorded',
          body: 'UGX 50,000 recorded.',
          dateLabel: 'Today',
          isRead: false,
        ),
      ];

      when(() => mockGetNotifs()).thenAnswer((_) async => const Right(items));
      when(() => mockMarkRead('n1')).thenAnswer(
        (_) async => Right(items.first.copyWith(isRead: true)),
      );
      when(() => mockMarkAll()).thenAnswer((_) async => const Right(unit));
      when(() => mockGetUnread()).thenAnswer((_) async => const Right(1));

      final unreadCubit = UnreadCountCubit(
        getUnreadCount: mockGetUnread,
        realtimeService: realtime,
      );
      final notifBloc = NotificationsBloc(
        getNotifications: mockGetNotifs,
        markNotificationRead: mockMarkRead,
        markAllNotificationsRead: mockMarkAll,
        unreadCountCubit: unreadCubit,
        realtimeService: realtime,
      );

      notifBloc.add(const NotificationsRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(unreadCubit.state, 2);

      notifBloc.add(const NotificationReadMarked('n1'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(unreadCubit.state, 1);

      when(() => mockGetUnread()).thenAnswer((_) async => const Right(0));
      notifBloc.add(const AllNotificationsReadMarked());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(unreadCubit.state, 0);

      await notifBloc.close();
      await unreadCubit.close();
    });

    testWidgets('AvatarBellHeader reacts live to UnreadCountCubit instead of staying stuck',
        (tester) async {
      when(() => mockGetUnread()).thenAnswer((_) async => const Right(2));
      final cubit = UnreadCountCubit(
        getUnreadCount: mockGetUnread,
        realtimeService: realtime,
      );
      addTearDown(cubit.close);
      await cubit.refresh();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: BlocProvider<UnreadCountCubit>.value(
              value: cubit,
              child: const AvatarBellHeader(unreadCount: 2),
            ),
          ),
        ),
      );
      expect(find.text('2'), findsOneWidget);

      cubit.setCount(1);
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);

      cubit.setCount(0);
      await tester.pumpAndSettle();
      expect(find.text('0'), findsNothing);
      expect(find.text('1'), findsNothing);
    });
  });

  group('MessagesBloc chronological ordering & read receipts', () {
    test('orders messages chronologically and marks sent messages read on chat_messages_read',
        () async {
      final mockGet = MockGetMessages();
      final mockSend = MockSendMessage();
      final mockMarkRead = MockMarkMessagesRead();

      when(() => mockGet()).thenAnswer(
        (_) async => Right(
          ChatThread(
            messages: [
              ChatMessage(
                id: '2',
                text: 'Second',
                isFromMe: true,
                dateLabel: 'Today',
                isRead: false,
                createdAt: DateTime.utc(2026, 12, 16, 10, 5),
              ),
              ChatMessage(
                id: '1',
                text: 'First',
                isFromMe: true,
                dateLabel: 'Today',
                isRead: false,
                createdAt: DateTime.utc(2026, 12, 16, 10, 0),
              ),
            ],
            unreadNotifications: 0,
          ),
        ),
      );
      when(() => mockMarkRead()).thenAnswer((_) async => const Right(unit));

      final bloc = MessagesBloc(
        getMessages: mockGet,
        sendMessage: mockSend,
        markMessagesRead: mockMarkRead,
        realtimeService: realtime,
      );
      bloc.add(const MessagesRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // Chronologically sorted: First -> Second
      expect(bloc.state.messages.map((m) => m.text).toList(), ['First', 'Second']);
      expect(bloc.state.messages.every((m) => !m.isRead), isTrue);

      // Admin opens thread -> member messages marked read live
      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.chatMessagesRead,
          data: {'member_id': 1, 'reader_role': 'admin'},
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.messages.every((m) => m.isRead), isTrue);

      // Admin sends reply -> appended chronologically & markRepliesRead invoked
      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.chatMessageCreated,
          data: {
            'id': '3',
            'text': 'Reply from support',
            'sender_role': 'admin',
            'date_label': 'Today',
            'is_read': false,
            'created_at': '2026-12-16T10:10:00Z',
          },
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.messages.map((m) => m.text).toList(), [
        'First',
        'Second',
        'Reply from support',
      ]);
      verify(() => mockMarkRead()).called(1);

      await bloc.close();
    });
  });
}
