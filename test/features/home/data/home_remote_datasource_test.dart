import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/network/dio_client.dart';
import 'package:harvest_haven_mobile/features/home/data/datasources/home_remote_datasource.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mock_http_adapter.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockSecureStore store;

  setUp(() {
    store = MockSecureStore();
    when(() => store.readToken()).thenAnswer((_) async => 'tok-home');
    when(() => store.readRefreshToken()).thenAnswer((_) async => null);
    when(() => store.clear()).thenAnswer((_) async {});
  });

  Dio createDio(QueuedMockAdapter adapter) {
    return buildDio(store, baseUrl: 'http://10.0.2.2:8000/api/mobile')
      ..httpClientAdapter = adapter;
  }

  test('getDashboard sends GET /dashboard/ with Bearer token and parses safely',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'display_name': 'Member',
          'total_balance': '484010.00',
          'change_percent': '48.7',
          'withdrawals': '400000.00',
          'charges': 1490,
          'deposits': 560000,
          'last_month': 325500,
          'this_month': 560000,
          'target_name': 'School Fees',
          'target_progress': '0.36',
          'received_today': '20000.00',
          'withdrawn_today': 0,
          'unread_notifications': 3,
        },
      ),
    ]);
    final ds = HomeRemoteDataSourceImpl(createDio(adapter));

    final summary = await ds.getDashboard();

    expect(adapter.lastRequest.method, 'GET');
    expect(adapter.lastRequest.path, '/dashboard/');
    expect(adapter.lastRequest.headers['Authorization'], 'Bearer tok-home');
    expect(summary.totalBalance, 484010);
    expect(summary.changePercent, 48.7);
    expect(summary.receivedToday, 20000);
    expect(summary.unreadNotifications, 3);
  });

  test('getAnalytics sends GET /analytics/ with Bearer token and parses series',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'total_saving_this_month': '5300000.00',
          'balance': '1000.00',
          'selected_month': 'Apr',
          'unread_notifications': 2,
          'balance_series': [
            {'month': 'Jan', 'low': '20', 'mid': '40', 'high': '60'},
          ],
          'monthly_savings': [
            {'month': 'JAN', 'amount': '370.00'},
          ],
        },
      ),
    ]);
    final ds = HomeRemoteDataSourceImpl(createDio(adapter));

    final analytics = await ds.getAnalytics();

    expect(adapter.lastRequest.method, 'GET');
    expect(adapter.lastRequest.path, '/analytics/');
    expect(adapter.lastRequest.headers['Authorization'], 'Bearer tok-home');
    expect(analytics.totalSavingThisMonth, 5300000);
    expect(analytics.balance, 1000);
    expect(analytics.balanceSeries.single.high, 60.0);
    expect(analytics.monthlySavings.single.amount, 370);
  });

  test('getDashboard maps 401 to UnauthorizedException', () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 401,
        body: {'detail': 'Authentication credentials were not provided.'},
      ),
    ]);
    final ds = HomeRemoteDataSourceImpl(createDio(adapter));

    await expectLater(ds.getDashboard(), throwsA(isA<UnauthorizedException>()));
  });
}
