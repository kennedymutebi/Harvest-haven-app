import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';

/// JSON model for [ChatMessage] (`/api/mobile/messages/`).
class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    required super.text,
    required super.isFromMe,
    required super.dateLabel,
    super.isRead = false,
    super.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: JsonParsers.parseString(json['id']),
      text: JsonParsers.parseString(json['text']),
      isFromMe: JsonParsers.parseBool(json['is_from_me']),
      dateLabel:
          JsonParsers.parseNullableString(json['date_label'], emptyAsNull: true) ??
              'Today',
      isRead: JsonParsers.parseBool(json['is_read']),
      createdAt: JsonParsers.parseNullableDateTime(json['created_at']),
    );
  }
}

/// JSON model for [ChatThread] (`GET /api/mobile/messages/`).
class ChatThreadModel extends ChatThread {
  const ChatThreadModel({
    required super.messages,
    super.unreadNotifications = 0,
  });

  factory ChatThreadModel.fromJson(Map<String, dynamic> json) {
    final rawMessages =
        JsonParsers.extractMapList(json, const ['messages', 'results']);
    return ChatThreadModel(
      unreadNotifications: JsonParsers.parseInt(json['unread_notifications']),
      messages: rawMessages
          .map(ChatMessageModel.fromJson)
          .toList(growable: false),
    );
  }
}
