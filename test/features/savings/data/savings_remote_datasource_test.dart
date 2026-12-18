import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/network/dio_client.dart';
import 'package:harvest_haven_mobile/features/savings/data/datasources/savings_remote_datasource.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mock_http_adapter.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockSecureStore store;

  setUp(() {
    store = MockSecureStore();
    when(() => store.readToken()).thenAnswer((_) async => 'tok-savings');
    when(() => store.readRefreshToken()).thenAnswer((_) async => null);
    when(() => store.clear()).thenAnswer((_) async {});
  });

  Dio createDio(QueuedMockAdapter adapter) {
    return buildDio(store, baseUrl: 'http://10.0.2.2:8000/api/mobile')
      ..httpClientAdapter = adapter;
  }

  test('getSavings calls GET /savings/ with Bearer token and parses ledger',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'total_amount': '3200000.00',
          'unread_notifications': 2,
          'count': 1,
          'page': 1,
          'page_size': 20,
          'next': null,
          'previous': null,
          'entries': [
            {'id': '10', 'date': '2026-10-04', 'amount': '500000.00'},
          ],
        },
      ),
    ]);
    final ds = SavingsRemoteDataSourceImpl(createDio(adapter));

    final ledger = await ds.getSavings();

    expect(adapter.lastRequest.method, 'GET');
    expect(adapter.lastRequest.path, '/savings/');
    expect(adapter.lastRequest.headers['Authorization'], 'Bearer tok-savings');
    expect(ledger.totalAmount, 3200000);
    expect(ledger.unreadNotifications, 2);
    expect(ledger.entries.single.amount, 500000);
  });

  test('getWithdrawals calls GET /withdrawals/ with Bearer token and parses ledger',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'total_amount': '150000.00',
          'unread_notifications': 0,
          'count': 1,
          'page': 1,
          'page_size': 20,
          'next': null,
          'previous': null,
          'entries': [
            {'id': '21', 'date': '2026-10-08', 'amount': '150000.00'},
          ],
        },
      ),
    ]);
    final ds = SavingsRemoteDataSourceImpl(createDio(adapter));

    final ledger = await ds.getWithdrawals();

    expect(adapter.lastRequest.method, 'GET');
    expect(adapter.lastRequest.path, '/withdrawals/');
    expect(adapter.lastRequest.headers['Authorization'], 'Bearer tok-savings');
    expect(ledger.totalAmount, 150000);
    expect(ledger.entries.single.id, '21');
  });

  test('getWithdrawals maps 401 to UnauthorizedException', () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(statusCode: 401, body: {'detail': 'Unauthorized'}),
    ]);
    final ds = SavingsRemoteDataSourceImpl(createDio(adapter));

    await expectLater(
      ds.getWithdrawals(),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  test('getSavings and getWithdrawals pass explicit from/to query params when provided',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {'total_amount': '0', 'unread_notifications': 0, 'entries': []},
      ),
      const MockHttpResponse(
        statusCode: 200,
        body: {'total_amount': '0', 'unread_notifications': 0, 'entries': []},
      ),
    ]);
    final ds = SavingsRemoteDataSourceImpl(createDio(adapter));

    await ds.getSavings(from: DateTime(2026, 11, 1), to: DateTime(2026, 11, 30));
    expect(adapter.lastRequest.queryParameters, {
      'from': '2026-11-01',
      'to': '2026-11-30',
    });

    await ds.getWithdrawals(from: DateTime(2026, 10, 1), to: DateTime(2026, 10, 31));
    expect(adapter.lastRequest.queryParameters, {
      'from': '2026-10-01',
      'to': '2026-10-31',
    });
  });
}
