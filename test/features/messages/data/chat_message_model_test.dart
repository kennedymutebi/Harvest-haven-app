import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/features/messages/data/models/chat_message_model.dart';

void main() {
  test('ChatMessageModel.fromJson reads all fields', () {
    final model = ChatMessageModel.fromJson({
      'id': 1,
      'text': 'Account number: AMT001 Confirmed',
      'is_from_me': false,
      'date_label': '8/10/2018',
    });

    expect(model.id, '1');
    expect(model.text, 'Account number: AMT001 Confirmed');
    expect(model.isFromMe, isFalse);
    expect(model.dateLabel, '8/10/2018');
  });

  test('ChatThreadModel.fromJson parses unread count and messages', () {
    final thread = ChatThreadModel.fromJson({
      'unread_notifications': 3,
      'messages': [
        {'id': '1', 'text': 'Hello', 'is_from_me': true, 'date_label': 'Today'},
      ],
    });

    expect(thread.unreadNotifications, 3);
    expect(thread.messages.length, 1);
    expect(thread.messages.first.isFromMe, isTrue);
  });
}
