import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/network/dio_client.dart';
import 'package:harvest_haven_mobile/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mock_http_adapter.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockSecureStore store;

  setUp(() {
    store = MockSecureStore();
    when(() => store.readToken()).thenAnswer((_) async => 'tok-notif');
    when(() => store.readRefreshToken()).thenAnswer((_) async => null);
    when(() => store.clear()).thenAnswer((_) async {});
  });

  Dio createDio(QueuedMockAdapter adapter) {
    return buildDio(store, baseUrl: 'http://10.0.2.2:8000/api/mobile')
      ..httpClientAdapter = adapter;
  }

  test('getNotifications sends GET /notifications/ with Bearer token and parses results',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'unread_count': 1,
          'count': 1,
          'page': 1,
          'page_size': 20,
          'next': null,
          'previous': null,
          'results': [
            {
              'id': '12',
              'category': 'saving',
              'title': 'Deposit received',
              'body': 'Your deposit was recorded.',
              'date_label': 'Today',
              'is_read': false,
              'created_at': '2026-10-04T10:00:00Z',
            },
          ],
        },
      ),
    ]);
    final ds = NotificationsRemoteDataSourceImpl(createDio(adapter));

    final items = await ds.getNotifications();

    expect(adapter.lastRequest.method, 'GET');
    expect(adapter.lastRequest.path, '/notifications/');
    expect(adapter.lastRequest.headers['Authorization'], 'Bearer tok-notif');
    expect(items.single.id, '12');
    expect(items.single.category, NotificationCategory.saving);
    expect(items.single.isRead, isFalse);
  });

  test('markAsRead sends PATCH /notifications/{id}/read/ and markAllAsRead posts read-all',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'id': '12',
          'category': 'saving',
          'title': 'Deposit received',
          'body': 'Your deposit was recorded.',
          'date_label': 'Today',
          'is_read': true,
        },
      ),
      const MockHttpResponse(
        statusCode: 200,
        body: {'updated': 2, 'unread_count': 0},
      ),
    ]);
    final ds = NotificationsRemoteDataSourceImpl(createDio(adapter));

    final updated = await ds.markAsRead('12');
    await ds.markAllAsRead();

    expect(updated.isRead, isTrue);
    expect(adapter.requests[0].method, 'PATCH');
    expect(adapter.requests[0].path, '/notifications/12/read/');
    expect(adapter.requests[1].method, 'POST');
    expect(adapter.requests[1].path, '/notifications/read-all/');
  });
}
