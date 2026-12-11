import 'package:equatable/equatable.dart';

/// A single chat message between the member and Twezimbe support.
class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isFromMe,
    required this.dateLabel,
  });

  final String id;
  final String text;
  final bool isFromMe;
  final String dateLabel; // e.g. "8/10/2018", "Today"

  @override
  List<Object?> get props => [id, text, isFromMe, dateLabel];
}

/// Thread payload for `ChatPage`.
class ChatThread extends Equatable {
  const ChatThread({
    required this.messages,
    this.unreadNotifications = 0,
  });

  final List<ChatMessage> messages;
  final int unreadNotifications;

  @override
  List<Object?> get props => [messages, unreadNotifications];
}
