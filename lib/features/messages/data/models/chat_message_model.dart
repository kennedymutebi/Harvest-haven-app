import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';

/// JSON model for [ChatMessage].
///
/// Expected item JSON shape once backend endpoints are defined:
/// ```json
/// {
///   "id": "m-1",
///   "text": "Account number: AMT001 Confirmed",
///   "is_from_me": false,
///   "date_label": "8/10/2018"
/// }
/// ```
class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    required super.text,
    required super.isFromMe,
    required super.dateLabel,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'].toString(),
      text: json['text'] as String,
      isFromMe: (json['is_from_me'] as bool?) ?? false,
      dateLabel: (json['date_label'] as String?) ?? 'Today',
    );
  }
}

/// JSON model for [ChatThread].
///
/// Expected response JSON shape:
/// `{ "unread_notifications": 3, "messages": [ ... ] }`
class ChatThreadModel extends ChatThread {
  const ChatThreadModel({
    required super.messages,
    super.unreadNotifications = 0,
  });

  factory ChatThreadModel.fromJson(Map<String, dynamic> json) {
    final rawMessages = (json['messages'] as List<dynamic>? ?? const []);
    return ChatThreadModel(
      unreadNotifications:
          ((json['unread_notifications'] as num?) ?? 0).toInt(),
      messages: rawMessages
          .map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}
