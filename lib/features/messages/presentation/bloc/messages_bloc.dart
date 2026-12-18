import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_event.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:harvest_haven_mobile/features/messages/domain/usecases/get_messages.dart';
import 'package:harvest_haven_mobile/features/messages/domain/usecases/mark_messages_read.dart';
import 'package:harvest_haven_mobile/features/messages/domain/usecases/send_message.dart';

// ---------- events ----------
sealed class MessagesEvent extends Equatable {
  const MessagesEvent();
  @override
  List<Object?> get props => [];
}

class MessagesRequested extends MessagesEvent {
  const MessagesRequested();
}

class MessageSent extends MessagesEvent {
  const MessageSent(this.text);
  final String text;

  @override
  List<Object?> get props => [text];
}

class MessagesReadMarked extends MessagesEvent {
  const MessagesReadMarked();
}

class _RealtimeMessagesEventReceived extends MessagesEvent {
  const _RealtimeMessagesEventReceived(this.event);
  final RealtimeEvent event;

  @override
  List<Object?> get props => [event];
}

// ---------- state ----------
class MessagesState extends Equatable {
  const MessagesState({
    this.status = ViewStatus.initial,
    this.sendStatus = ViewStatus.initial,
    this.thread,
    this.message,
  });

  final ViewStatus status;
  final ViewStatus sendStatus;
  final ChatThread? thread;
  final String? message;

  List<ChatMessage> get messages => thread?.messages ?? const [];

  /// [message] is intentionally not carried forward so stale errors clear.
  MessagesState copyWith({
    ViewStatus? status,
    ViewStatus? sendStatus,
    ChatThread? thread,
    String? message,
  }) =>
      MessagesState(
        status: status ?? this.status,
        sendStatus: sendStatus ?? this.sendStatus,
        thread: thread ?? this.thread,
        message: message,
      );

  @override
  List<Object?> get props => [status, sendStatus, thread, message];
}

List<ChatMessage> _mergeChronologically(
  List<ChatMessage> existing,
  Iterable<ChatMessage> incoming,
) {
  final byId = <String, ChatMessage>{};
  for (final msg in existing) {
    byId[msg.id] = msg;
  }
  for (final msg in incoming) {
    byId[msg.id] = msg;
  }
  final merged = byId.values.toList();
  // Only re-sort when timestamps are available; otherwise preserve insertion order.
  final hasTimestamps = merged.any((m) => m.createdAt != null);
  if (hasTimestamps) {
    merged.sort((a, b) {
      final at = a.createdAt;
      final bt = b.createdAt;
      if (at != null && bt != null) {
        final cmp = at.compareTo(bt);
        if (cmp != 0) return cmp;
      } else if (at != null) {
        return 1;
      } else if (bt != null) {
        return -1;
      }
      final ai = int.tryParse(a.id);
      final bi = int.tryParse(b.id);
      if (ai != null && bi != null) return ai.compareTo(bi);
      return a.id.compareTo(b.id);
    });
  }
  return List<ChatMessage>.unmodifiable(merged);
}

// ---------- bloc ----------
class MessagesBloc extends Bloc<MessagesEvent, MessagesState> {
  MessagesBloc({
    required GetMessages getMessages,
    required SendMessage sendMessage,
    MarkMessagesRead? markMessagesRead,
    RealtimeService? realtimeService,
  })  : _getMessages = getMessages,
        _sendMessage = sendMessage,
        _markMessagesRead = markMessagesRead,
        super(const MessagesState()) {
    on<MessagesRequested>(_onMessagesRequested);
    on<MessageSent>(_onMessageSent);
    on<MessagesReadMarked>(_onMessagesReadMarked);
    on<_RealtimeMessagesEventReceived>(_onRealtimeEvent);
    _realtimeSub = realtimeService?.events.listen((ev) {
      if (!isClosed) {
        add(_RealtimeMessagesEventReceived(ev));
      }
    });
  }

  final GetMessages _getMessages;
  final SendMessage _sendMessage;
  final MarkMessagesRead? _markMessagesRead;
  StreamSubscription<RealtimeEvent>? _realtimeSub;

  Future<void> _onMessagesRequested(
    MessagesRequested event,
    Emitter<MessagesState> emit,
  ) async {
    emit(state.copyWith(status: ViewStatus.loading));
    final result = await _getMessages();
    result.fold(
      (failure) => emit(
        state.copyWith(status: ViewStatus.failure, message: failure.message),
      ),
      (thread) => emit(
        state.copyWith(
          status: ViewStatus.success,
          thread: ChatThread(
            messages: _mergeChronologically(const [], thread.messages),
            unreadNotifications: thread.unreadNotifications,
          ),
        ),
      ),
    );
  }

  Future<void> _onMessageSent(
    MessageSent event,
    Emitter<MessagesState> emit,
  ) async {
    emit(state.copyWith(sendStatus: ViewStatus.loading));
    final result = await _sendMessage(event.text);
    result.fold(
      (failure) => emit(
        state.copyWith(
          sendStatus: ViewStatus.failure,
          message: failure.message,
        ),
      ),
      (sent) {
        final current = state.thread;
        final updated = _mergeChronologically(
          current?.messages ?? const [],
          [sent],
        );
        emit(
          state.copyWith(
            sendStatus: ViewStatus.success,
            thread: ChatThread(
              messages: updated,
              unreadNotifications: current?.unreadNotifications ?? 0,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onMessagesReadMarked(
    MessagesReadMarked event,
    Emitter<MessagesState> emit,
  ) async {
    final current = state.thread;
    if (current != null) {
      final updated = current.messages
          .map((m) => !m.isFromMe ? m.copyWith(isRead: true) : m)
          .toList(growable: false);
      emit(
        state.copyWith(
          thread: ChatThread(
            messages: updated,
            unreadNotifications: current.unreadNotifications,
          ),
        ),
      );
    }
    await _markMessagesRead?.call();
  }

  void _onRealtimeEvent(
    _RealtimeMessagesEventReceived wrapper,
    Emitter<MessagesState> emit,
  ) {
    final event = wrapper.event;
    final current = state.thread;

    if (event.type == RealtimeEventType.chatMessageCreated) {
      final id = JsonParsers.parseString(event.data['id']);
      final text = JsonParsers.parseString(event.data['text']);
      if (id.isEmpty || text.isEmpty) return;

      final senderRole =
          JsonParsers.parseString(event.data['sender_role']).toLowerCase();
      final isFromMe = event.data.containsKey('is_from_me')
          ? JsonParsers.parseBool(event.data['is_from_me'])
          : senderRole == 'member';
      final dateLabel = JsonParsers.parseString(
        event.data['date_label'],
        fallback: 'Today',
      );
      final incoming = ChatMessage(
        id: id,
        text: text,
        isFromMe: isFromMe,
        dateLabel: dateLabel,
        isRead: JsonParsers.parseBool(event.data['is_read']),
        createdAt: JsonParsers.parseNullableDateTime(event.data['created_at']),
      );

      final existing = current?.messages ?? const <ChatMessage>[];
      final updated = _mergeChronologically(existing, [incoming]);
      emit(
        state.copyWith(
          status: ViewStatus.success,
          thread: ChatThread(
            messages: updated,
            unreadNotifications: current?.unreadNotifications ?? 0,
          ),
        ),
      );
      if (!isFromMe) {
        unawaited(_markMessagesRead?.call());
      }
      return;
    }

    if (event.type == RealtimeEventType.chatMessagesRead && current != null) {
      final readerRole =
          JsonParsers.parseString(event.data['reader_role']).toLowerCase();
      if (readerRole == 'admin') {
        final updated = current.messages
            .map((m) => m.isFromMe ? m.copyWith(isRead: true) : m)
            .toList(growable: false);
        emit(
          state.copyWith(
            thread: ChatThread(
              messages: updated,
              unreadNotifications: current.unreadNotifications,
            ),
          ),
        );
      } else if (readerRole == 'member') {
        final updated = current.messages
            .map((m) => !m.isFromMe ? m.copyWith(isRead: true) : m)
            .toList(growable: false);
        emit(
          state.copyWith(
            thread: ChatThread(
              messages: updated,
              unreadNotifications: current.unreadNotifications,
            ),
          ),
        );
      }
      return;
    }

    if (current == null) return;

    if (event.type == RealtimeEventType.notificationCreated) {
      final explicit = event.data['unread_count'];
      final nextUnread = explicit is int
          ? explicit
          : current.unreadNotifications + 1;
      emit(
        state.copyWith(
          thread: ChatThread(
            messages: current.messages,
            unreadNotifications: nextUnread,
          ),
        ),
      );
    } else if (event.type == RealtimeEventType.notificationRead) {
      final explicit = event.data['unread_count'];
      final nextUnread = explicit is int
          ? explicit
          : (current.unreadNotifications - 1).clamp(0, 1 << 30);
      emit(
        state.copyWith(
          thread: ChatThread(
            messages: current.messages,
            unreadNotifications: nextUnread,
          ),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _realtimeSub?.cancel();
    return super.close();
  }
}
