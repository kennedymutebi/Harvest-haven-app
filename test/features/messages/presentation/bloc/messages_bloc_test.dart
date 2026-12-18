import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_event.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:harvest_haven_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetMessages getMessages;
  late MockSendMessage sendMessage;

  const initialMsg = ChatMessage(
    id: 'm-1',
    text: 'Hello',
    isFromMe: false,
    dateLabel: '8/10/2018',
  );
  const sentMsg = ChatMessage(
    id: 'm-2',
    text: 'Thanks!',
    isFromMe: true,
    dateLabel: 'Today',
  );
  const thread = ChatThread(unreadNotifications: 3, messages: [initialMsg]);

  setUp(() {
    getMessages = MockGetMessages();
    sendMessage = MockSendMessage();
  });

  blocTest<MessagesBloc, MessagesState>(
    'MessagesRequested emits [loading, success] with thread',
    build: () {
      when(() => getMessages()).thenAnswer((_) async => const Right(thread));
      return MessagesBloc(getMessages: getMessages, sendMessage: sendMessage);
    },
    act: (b) => b.add(const MessagesRequested()),
    expect: () => const [
      MessagesState(status: ViewStatus.loading),
      MessagesState(status: ViewStatus.success, thread: thread),
    ],
  );

  blocTest<MessagesBloc, MessagesState>(
    'MessageSent appends new message on success',
    build: () {
      when(() => sendMessage('Thanks!'))
          .thenAnswer((_) async => const Right(sentMsg));
      return MessagesBloc(getMessages: getMessages, sendMessage: sendMessage);
    },
    seed: () => const MessagesState(status: ViewStatus.success, thread: thread),
    act: (b) => b.add(const MessageSent('Thanks!')),
    expect: () => const [
      MessagesState(
        status: ViewStatus.success,
        sendStatus: ViewStatus.loading,
        thread: thread,
      ),
      MessagesState(
        status: ViewStatus.success,
        sendStatus: ViewStatus.success,
        thread: ChatThread(
          unreadNotifications: 3,
          messages: [initialMsg, sentMsg],
        ),
      ),
    ],
  );

  blocTest<MessagesBloc, MessagesState>(
    'MessageSent emits failure message when sending fails',
    build: () {
      when(() => sendMessage('Thanks!'))
          .thenAnswer((_) async => const Left(NetworkFailure()));
      return MessagesBloc(getMessages: getMessages, sendMessage: sendMessage);
    },
    seed: () => const MessagesState(status: ViewStatus.success, thread: thread),
    act: (b) => b.add(const MessageSent('Thanks!')),
    expect: () => const [
      MessagesState(
        status: ViewStatus.success,
        sendStatus: ViewStatus.loading,
        thread: thread,
      ),
      MessagesState(
        status: ViewStatus.success,
        sendStatus: ViewStatus.failure,
        thread: thread,
        message: 'No internet connection',
      ),
    ],
  );

  test('realtime admin chat_message_created and notification_created update thread live', () async {
    final store = MockSecureStore();
    final realtime = RealtimeService(store: store, enabled: false);
    final markRead = MockMarkMessagesRead();
    when(() => markRead()).thenAnswer((_) async => const Right(unit));

    final bloc = MessagesBloc(
      getMessages: getMessages,
      sendMessage: sendMessage,
      markMessagesRead: markRead,
      realtimeService: realtime,
    );
    when(() => getMessages()).thenAnswer((_) async => const Right(thread));
    bloc.add(const MessagesRequested());
    await Future<void>.delayed(const Duration(milliseconds: 20));

    realtime.emitEvent(
      const RealtimeEvent(
        type: RealtimeEventType.chatMessageCreated,
        data: {
          'id': 'm-3',
          'sender_role': 'admin',
          'text': 'We received your saving!',
          'date_label': 'Today',
          'is_read': false,
          'created_at': '2026-12-17T03:10:00+03:00',
        },
      ),
    );
    realtime.emitEvent(
      const RealtimeEvent(
        type: RealtimeEventType.notificationCreated,
        data: {
          'id': 'n-9',
          'category': 'alert',
          'title': 'New reply from Support',
          'body': 'We received your saving!',
          'unread_count': 4,
        },
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.messages.length, 2);
    expect(bloc.state.messages.last.id, 'm-3');
    expect(bloc.state.messages.last.text, 'We received your saving!');
    expect(bloc.state.messages.last.isFromMe, isFalse);
    expect(bloc.state.thread?.unreadNotifications, 4);
    verify(() => markRead()).called(1);

    await bloc.close();
    await realtime.dispose();
  });
}
