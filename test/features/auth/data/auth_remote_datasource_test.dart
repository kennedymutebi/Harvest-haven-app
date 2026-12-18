import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/network/dio_client.dart';
import 'package:harvest_haven_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mock_http_adapter.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockSecureStore store;

  setUp(() {
    store = MockSecureStore();
    when(() => store.readToken()).thenAnswer((_) async => null);
    when(() => store.readRefreshToken()).thenAnswer((_) async => null);
  });

  Dio createDio(QueuedMockAdapter adapter) {
    return buildDio(store, baseUrl: 'http://10.0.2.2:8000/api/mobile')
      ..httpClientAdapter = adapter;
  }

  test('signIn posts to /auth/login/ and parses tokens + user', () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'token': 'access-1',
          'access': 'access-1',
          'refresh': 'refresh-1',
          'user': {
            'id': '42',
            'membership_id': 'MEM042',
            'username': 'member1',
            'full_name': 'Member One',
            'role': 'member',
          },
        },
      ),
    ]);
    final ds = AuthRemoteDataSourceImpl(createDio(adapter));

    final user = await ds.signIn(username: 'member1', password: 'secret');

    expect(adapter.lastRequest.method, 'POST');
    expect(adapter.lastRequest.path, '/auth/login/');
    expect(adapter.lastRequest.data, {'username': 'member1', 'password': 'secret'});
    expect(user.id, '42');
    expect(user.membershipId, 'MEM042');
    expect(user.token, 'access-1');
    expect(user.refreshToken, 'refresh-1');
  });

  test('signUp posts user_id, username, code, password to /auth/register/', () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 201,
        body: {
          'token': 'access-2',
          'access': 'access-2',
          'refresh': 'refresh-2',
          'user': {
            'id': '11',
            'membership_id': 'MEM011',
            'username': 'member2',
            'full_name': 'Member Two',
            'role': 'member',
          },
        },
      ),
    ]);
    final ds = AuthRemoteDataSourceImpl(createDio(adapter));

    final user = await ds.signUp(
      username: 'member2',
      userId: 'MEM011',
      code: '123456',
      password: 'secret',
    );

    expect(adapter.lastRequest.method, 'POST');
    expect(adapter.lastRequest.path, '/auth/register/');
    expect(adapter.lastRequest.data, {
      'username': 'member2',
      'user_id': 'MEM011',
      'code': '123456',
      'password': 'secret',
    });
    expect(user.token, 'access-2');
    expect(user.refreshToken, 'refresh-2');
  });

  test('requestResetCode, verifyResetCode, changePassword, and logout hit expected paths',
      () async {
    when(() => store.readToken()).thenAnswer((_) async => 'access-1');
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(statusCode: 200, body: {'message': 'ok'}),
      const MockHttpResponse(statusCode: 200, body: {'reset_token': 'uuid-123'}),
      const MockHttpResponse(statusCode: 200, body: {'message': 'done'}),
      const MockHttpResponse(statusCode: 200, body: {'message': 'logged out'}),
    ]);
    final ds = AuthRemoteDataSourceImpl(createDio(adapter));

    await ds.requestResetCode(userId: 'MEM011', email: 'a@b.test');
    final token = await ds.verifyResetCode(userId: 'MEM011', code: '654321');
    await ds.changePassword(resetToken: token, newPassword: 'newpassword');
    await ds.logout(refreshToken: 'refresh-1');

    expect(token, 'uuid-123');
    expect(adapter.requests[0].path, '/auth/forgot-password/');
    expect(adapter.requests[1].path, '/auth/verify-code/');
    expect(adapter.requests[2].path, '/auth/reset-password/');
    expect(adapter.requests[3].path, '/auth/logout/');
    expect(adapter.requests[3].headers['Authorization'], 'Bearer access-1');
  });

  test('401 on signIn throws UnauthorizedException with backend detail', () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 401,
        body: {'detail': 'Invalid username or password.'},
      ),
    ]);
    final ds = AuthRemoteDataSourceImpl(createDio(adapter));

    await expectLater(
      ds.signIn(username: 'x', password: 'y'),
      throwsA(
        isA<UnauthorizedException>().having(
          (e) => e.message,
          'message',
          'Invalid username or password.',
        ),
      ),
    );
  });
}
