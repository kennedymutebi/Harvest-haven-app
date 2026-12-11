import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:harvest_haven_mobile/features/messages/domain/usecases/get_messages.dart';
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

// ---------- bloc ----------
class MessagesBloc extends Bloc<MessagesEvent, MessagesState> {
  MessagesBloc({
    required GetMessages getMessages,
    required SendMessage sendMessage,
  })  : _getMessages = getMessages,
        _sendMessage = sendMessage,
        super(const MessagesState()) {
    on<MessagesRequested>(_onMessagesRequested);
    on<MessageSent>(_onMessageSent);
  }

  final GetMessages _getMessages;
  final SendMessage _sendMessage;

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
        state.copyWith(status: ViewStatus.success, thread: thread),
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
        final updated = [...?current?.messages, sent];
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
}
