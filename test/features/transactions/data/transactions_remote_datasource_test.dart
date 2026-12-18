import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/network/dio_client.dart';
import 'package:harvest_haven_mobile/features/transactions/data/datasources/transactions_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/month_summary.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mock_http_adapter.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockSecureStore store;

  setUp(() {
    store = MockSecureStore();
    when(() => store.readToken()).thenAnswer((_) async => 'tok-tx');
    when(() => store.readRefreshToken()).thenAnswer((_) async => null);
    when(() => store.clear()).thenAnswer((_) async {});
  });

  Dio createDio(QueuedMockAdapter adapter) {
    return buildDio(store, baseUrl: 'http://10.0.2.2:8000/api/mobile')
      ..httpClientAdapter = adapter;
  }

  test('getTransactions calls GET /transactions/ with Bearer token', () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'unread_notifications': 1,
          'count': 1,
          'page': 1,
          'page_size': 20,
          'next': null,
          'previous': null,
          'entries': [
            {
              'id': 'tx-1',
              'type': 'deposit',
              'title': 'Deposit',
              'subtitle': 'Recorded',
              'amount': '50000.00',
              'date': '2026-10-04',
              'date_group': 'Today',
            },
          ],
        },
      ),
    ]);
    final ds = TransactionsRemoteDataSourceImpl(createDio(adapter));

    final report = await ds.getTransactions();

    expect(adapter.lastRequest.method, 'GET');
    expect(adapter.lastRequest.path, '/transactions/');
    expect(adapter.lastRequest.queryParameters, isEmpty);
    expect(adapter.lastRequest.headers['Authorization'], 'Bearer tok-tx');
    expect(report.unreadNotifications, 1);
    expect(report.entries.single.type, TransactionType.deposit);
    expect(report.entries.single.amount, 50000);
    expect(report.entries.single.date, DateTime(2026, 10, 4));
  });

  test('getTransactions forwards explicit from/to query params when picked', () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {'unread_notifications': 0, 'entries': []},
      ),
    ]);
    final ds = TransactionsRemoteDataSourceImpl(createDio(adapter));

    await ds.getTransactions(
      from: DateTime(2026, 9, 1),
      to: DateTime(2026, 9, 30),
    );
    expect(adapter.lastRequest.queryParameters, {
      'from': '2026-09-01',
      'to': '2026-09-30',
    });
  });

  test('getHistory calls GET /history/?period=daily and parses results',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'period': 'daily',
          'count': 1,
          'page': 1,
          'page_size': 20,
          'next': null,
          'previous': null,
          'results': [
            {
              'id': '2026-10-04',
              'period_label': 'Oct 4',
              'as_of_date': '2026-10-04',
              'total_collected': '100000.00',
              'total_withdrawn': '0.00',
              'charges': '1000.00',
              'closing_balance': '99000.00',
              'initially_expanded': true,
            },
          ],
        },
      ),
    ]);
    final ds = TransactionsRemoteDataSourceImpl(createDio(adapter));

    final history = await ds.getHistory(HistoryPeriod.daily);

    expect(adapter.lastRequest.method, 'GET');
    expect(adapter.lastRequest.path, '/history/');
    expect(adapter.lastRequest.queryParameters, {'period': 'daily'});
    expect(adapter.lastRequest.headers['Authorization'], 'Bearer tok-tx');
    expect(history.single.closingBalance, 99000);
  });

  test('getHistory(annual) requests period=monthly and aggregates by year',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'period': 'monthly',
          'results': [
            {
              'id': '2026-10',
              'period_label': 'October',
              'as_of_date': '2026-10-31',
              'total_collected': '300000.00',
              'total_withdrawn': '50000.00',
              'charges': '2000.00',
              'closing_balance': '450000.00',
              'initially_expanded': true,
            },
            {
              'id': '2026-09',
              'period_label': 'September',
              'as_of_date': '2026-09-30',
              'total_collected': '200000.00',
              'total_withdrawn': '0.00',
              'charges': '1000.00',
              'closing_balance': '200000.00',
              'initially_expanded': false,
            },
          ],
        },
      ),
    ]);
    final ds = TransactionsRemoteDataSourceImpl(createDio(adapter));

    final annual = await ds.getHistory(HistoryPeriod.annual);

    expect(adapter.lastRequest.queryParameters, {'period': 'monthly'});
    expect(annual.length, 1);
    expect(annual.single.periodLabel, '2026');
    expect(annual.single.totalCollected, 500000);
    expect(annual.single.totalWithdrawn, 50000);
    expect(annual.single.charges, 3000);
    expect(annual.single.closingBalance, 450000);
  });
}
