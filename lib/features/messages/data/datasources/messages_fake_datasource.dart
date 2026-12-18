import 'package:harvest_haven_mobile/features/messages/data/datasources/messages_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/messages/data/models/chat_message_model.dart';

/// DEVELOPMENT SAMPLE DATA — used only when `Env.useFakeApi == true`.
/// Conversation mirrors Figma `Message.png` and `Message (1).png`.
class MessagesFakeDataSource implements MessagesRemoteDataSource {
  MessagesFakeDataSource({this.delay = const Duration(milliseconds: 350)});
  final Duration delay;

  int _nextId = 10;

  // DEVELOPMENT SAMPLE CONVERSATION matching Message.png / Message (1).png.
  final List<ChatMessageModel> _messages = [
    const ChatMessageModel(
      id: 'm-1',
      text: 'Did you attempt to send us a complaint? Tell me the saving date '
          'where the money is not corresponding.',
      isFromMe: false,
      dateLabel: '8/10/2018',
    ),
    const ChatMessageModel(
      id: 'm-2',
      text: 'Yes',
      isFromMe: true,
      dateLabel: '8/10/2018',
    ),
    const ChatMessageModel(
      id: 'm-3',
      text: 'Account number: AMT001 Confirmed\nok tuli mukukola ko in not '
          'more than 10min',
      isFromMe: false,
      dateLabel: '8/10/2018',
    ),
    const ChatMessageModel(
      id: 'm-4',
      text: 'Thanks!',
      isFromMe: true,
      dateLabel: '8/10/2018',
    ),
  ];

  @override
  Future<ChatThreadModel> getMessages() async {
    await Future<void>.delayed(delay);
    return ChatThreadModel(
      unreadNotifications: 3,
      messages: List<ChatMessageModel>.unmodifiable(_messages),
    );
  }

  @override
  Future<ChatMessageModel> sendMessage(String text) async {
    await Future<void>.delayed(delay);
    final sent = ChatMessageModel(
      id: 'm-${_nextId++}',
      text: text,
      isFromMe: true,
      dateLabel: 'Today',
    );
    _messages.add(sent);
    return sent;
  }

  @override
  Future<void> markRepliesRead() async {
    for (var i = 0; i < _messages.length; i++) {
      final m = _messages[i];
      if (!m.isFromMe && !m.isRead) {
        _messages[i] = ChatMessageModel(
          id: m.id,
          text: m.text,
          isFromMe: m.isFromMe,
          dateLabel: m.dateLabel,
          isRead: true,
          createdAt: m.createdAt,
        );
      }
    }
  }
}
