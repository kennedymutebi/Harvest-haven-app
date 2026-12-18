import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/network/dio_client.dart';
import 'package:harvest_haven_mobile/features/messages/data/datasources/messages_remote_datasource.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mock_http_adapter.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockSecureStore store;

  setUp(() {
    store = MockSecureStore();
    when(() => store.readToken()).thenAnswer((_) async => 'tok-msg');
    when(() => store.readRefreshToken()).thenAnswer((_) async => null);
    when(() => store.clear()).thenAnswer((_) async {});
  });

  Dio createDio(QueuedMockAdapter adapter) {
    return buildDio(store, baseUrl: 'http://10.0.2.2:8000/api/mobile')
      ..httpClientAdapter = adapter;
  }

  test('getMessages calls GET /messages/ with Bearer token and parses thread',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'unread_notifications': 2,
          'count': 1,
          'page': 1,
          'page_size': 20,
          'next': null,
          'previous': null,
          'messages': [
            {
              'id': '5',
              'text': 'Welcome to support.',
              'is_from_me': false,
              'date_label': 'Today',
              'created_at': '2026-10-04T10:00:00Z',
            },
          ],
        },
      ),
    ]);
    final ds = MessagesRemoteDataSourceImpl(createDio(adapter));

    final thread = await ds.getMessages();

    expect(adapter.lastRequest.method, 'GET');
    expect(adapter.lastRequest.path, '/messages/');
    expect(adapter.lastRequest.headers['Authorization'], 'Bearer tok-msg');
    expect(thread.unreadNotifications, 2);
    expect(thread.messages.single.text, 'Welcome to support.');
    expect(thread.messages.single.isFromMe, isFalse);
  });

  test('sendMessage calls POST /messages/ with text and parses created message',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 201,
        body: {
          'id': '6',
          'text': 'Hello support',
          'is_from_me': true,
          'date_label': 'Today',
          'created_at': '2026-10-04T10:01:00Z',
        },
      ),
    ]);
    final ds = MessagesRemoteDataSourceImpl(createDio(adapter));

    final msg = await ds.sendMessage('Hello support');

    expect(adapter.lastRequest.method, 'POST');
    expect(adapter.lastRequest.path, '/messages/');
    expect(adapter.lastRequest.data, {'text': 'Hello support'});
    expect(msg.id, '6');
    expect(msg.isFromMe, isTrue);
  });
}
