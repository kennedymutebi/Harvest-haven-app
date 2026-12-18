import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/network/auth_session_events.dart';
import 'package:harvest_haven_mobile/core/network/dio_client.dart';
import 'package:harvest_haven_mobile/core/storage/secure_storage.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mock_http_adapter.dart';

class _MockSecureStore extends Mock implements SecureStore {}

void main() {
  late _MockSecureStore store;
  late AuthSessionEvents sessionEvents;

  setUp(() {
    store = _MockSecureStore();
    sessionEvents = AuthSessionEvents();
    when(() => store.readToken()).thenAnswer((_) async => null);
    when(() => store.readRefreshToken()).thenAnswer((_) async => null);
    when(() => store.saveToken(any())).thenAnswer((_) async {});
    when(() => store.saveRefreshToken(any())).thenAnswer((_) async {});
    when(() => store.clear()).thenAnswer((_) async {});
  });

  tearDown(() => sessionEvents.dispose());

  test('buildDio sets baseUrl, JSON headers, trailing slash, and bearer token', () async {
    when(() => store.readToken()).thenAnswer((_) async => 'access-token-123');
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(statusCode: 200, body: {'ok': true}),
    ]);
    final dio = buildDio(
      store,
      baseUrl: 'http://10.0.2.2:8000/api/mobile/',
      sessionEvents: sessionEvents,
    )..httpClientAdapter = adapter;

    await dio.get<Map<String, dynamic>>('/dashboard?foo=1');

    final req = adapter.lastRequest;
    expect(req.path, '/dashboard/?foo=1');
    expect(req.uri.toString(), 'http://10.0.2.2:8000/api/mobile/dashboard/?foo=1');
    expect(req.headers['Accept'], 'application/json');
    expect(req.headers['Authorization'], 'Bearer access-token-123');
  });

  test('buildDio omits Authorization header on public auth endpoints', () async {
    when(() => store.readToken()).thenAnswer((_) async => 'old-token');
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(statusCode: 200, body: {'ok': true}),
    ]);
    final dio = buildDio(
      store,
      baseUrl: 'http://10.0.2.2:8000/api/mobile',
      sessionEvents: sessionEvents,
    )..httpClientAdapter = adapter;

    await dio.post<Map<String, dynamic>>('/auth/login');

    final req = adapter.lastRequest;
    expect(req.path, '/auth/login/');
    expect(req.headers.containsKey('Authorization'), isFalse);
  });

  test('401 refreshes token once and retries the failed request', () async {
    var currentToken = 'expired-access';
    when(() => store.readToken()).thenAnswer((_) async => currentToken);
    when(() => store.readRefreshToken()).thenAnswer((_) async => 'refresh-1');
    when(() => store.saveToken(any())).thenAnswer((inv) async {
      currentToken = inv.positionalArguments.first as String;
    });

    final adapter = QueuedMockAdapter([
      const MockHttpResponse(statusCode: 401, body: {'detail': 'Token expired'}),
      const MockHttpResponse(
        statusCode: 200,
        body: {'access': 'fresh-access', 'refresh': 'refresh-2', 'token': 'fresh-access'},
      ),
      const MockHttpResponse(statusCode: 200, body: {'total_balance': 5000}),
    ]);
    final dio = buildDio(
      store,
      baseUrl: 'http://10.0.2.2:8000/api/mobile',
      sessionEvents: sessionEvents,
    )..httpClientAdapter = adapter;

    final res = await dio.get<Map<String, dynamic>>('/dashboard/');

    expect(res.statusCode, 200);
    expect(res.data?['total_balance'], 5000);
    expect(adapter.requests.length, 3);
    expect(adapter.requests[0].path, '/dashboard/');
    expect(adapter.requests[0].headers['Authorization'], 'Bearer expired-access');
    expect(adapter.requests[1].path, '/auth/token/refresh/');
    expect(adapter.requests[1].data, {'refresh': 'refresh-1'});
    expect(adapter.requests[2].path, '/dashboard/');
    expect(adapter.requests[2].headers['Authorization'], 'Bearer fresh-access');
    verify(() => store.saveToken('fresh-access')).called(1);
    verify(() => store.saveRefreshToken('refresh-2')).called(1);
    verifyNever(() => store.clear());
  });

  test('401 clears tokens and emits sessionExpired when refresh fails', () async {
    when(() => store.readToken()).thenAnswer((_) async => 'expired-access');
    when(() => store.readRefreshToken()).thenAnswer((_) async => 'bad-refresh');

    var expiredCount = 0;
    final sub = sessionEvents.onSessionExpired.listen((_) => expiredCount++);
    addTearDown(sub.cancel);

    final adapter = QueuedMockAdapter([
      const MockHttpResponse(statusCode: 401, body: {'detail': 'Expired'}),
      const MockHttpResponse(statusCode: 401, body: {'detail': 'Refresh invalid'}),
    ]);
    final dio = buildDio(
      store,
      baseUrl: 'http://10.0.2.2:8000/api/mobile',
      sessionEvents: sessionEvents,
    )..httpClientAdapter = adapter;

    await expectLater(
      dio.get<Map<String, dynamic>>('/dashboard/'),
      throwsA(isA<DioException>()),
    );
    await Future<void>.delayed(Duration.zero);

    verify(() => store.clear()).called(1);
    expect(expiredCount, 1);
  });

  test('401 on /auth/login/ does not attempt token refresh or clear store', () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(statusCode: 401, body: {'detail': 'Invalid credentials'}),
    ]);
    final dio = buildDio(
      store,
      baseUrl: 'http://10.0.2.2:8000/api/mobile',
      sessionEvents: sessionEvents,
    )..httpClientAdapter = adapter;

    await expectLater(
      dio.post<Map<String, dynamic>>('/auth/login/', data: {'username': 'u', 'password': 'p'}),
      throwsA(isA<DioException>()),
    );

    expect(adapter.requests.length, 1);
    verifyNever(() => store.clear());
  });
}
