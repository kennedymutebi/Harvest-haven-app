import 'package:equatable/equatable.dart';

/// A single chat message between the member and Twezimbe support.
class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isFromMe,
    required this.dateLabel,
    this.isRead = false,
    this.createdAt,
  });

  final String id;
  final String text;
  final bool isFromMe;
  final String dateLabel; // e.g. "8/10/2018", "Today"
  final bool isRead;
  final DateTime? createdAt;

  ChatMessage copyWith({bool? isRead}) => ChatMessage(
        id: id,
        text: text,
        isFromMe: isFromMe,
        dateLabel: dateLabel,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props => [id, text, isFromMe, dateLabel, isRead, createdAt];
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
