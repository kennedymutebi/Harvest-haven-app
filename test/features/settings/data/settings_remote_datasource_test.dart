import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/network/dio_client.dart';
import 'package:harvest_haven_mobile/features/settings/data/datasources/settings_remote_datasource.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mock_http_adapter.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockSecureStore store;

  setUp(() {
    store = MockSecureStore();
    when(() => store.readToken()).thenAnswer((_) async => 'tok-settings');
    when(() => store.readRefreshToken()).thenAnswer((_) async => null);
    when(() => store.clear()).thenAnswer((_) async {});
  });

  Dio createDio(QueuedMockAdapter adapter) {
    return buildDio(store, baseUrl: 'http://10.0.2.2:8000/api/mobile')
      ..httpClientAdapter = adapter;
  }

  test('getProfile calls GET /profile/ with Bearer token and parses fields',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'customer_id': 'MEM001',
          'full_name': 'Member One',
          'username': 'member1',
          'email': null,
          'phone_number': null,
          'avatar_id': 'preset_teal',
          'avatar_url': null,
          'language': 'English',
        },
      ),
    ]);
    final ds = SettingsRemoteDataSourceImpl(createDio(adapter));

    final profile = await ds.getProfile();

    expect(adapter.lastRequest.method, 'GET');
    expect(adapter.lastRequest.path, '/profile/');
    expect(adapter.lastRequest.headers['Authorization'], 'Bearer tok-settings');
    expect(profile.customerId, 'MEM001');
    expect(profile.avatarId, 'preset_teal');
    expect(profile.language, 'English');
  });

  test('updateAvatar and updateLanguage PATCH /profile/', () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'customer_id': 'MEM001',
          'full_name': 'Member One',
          'avatar_id': 'preset_navy',
          'avatar_url': null,
          'language': 'English',
        },
      ),
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'customer_id': 'MEM001',
          'full_name': 'Member One',
          'avatar_id': 'preset_navy',
          'avatar_url': null,
          'language': 'Luganda',
        },
      ),
    ]);
    final ds = SettingsRemoteDataSourceImpl(createDio(adapter));

    final p1 = await ds.updateAvatar('preset_navy');
    final p2 = await ds.updateLanguage('Luganda');

    expect(p1.avatarId, 'preset_navy');
    expect(adapter.requests[0].method, 'PATCH');
    expect(adapter.requests[0].path, '/profile/');
    expect(adapter.requests[0].data, {'avatar_id': 'preset_navy'});
    expect(p2.language, 'Luganda');
    expect(adapter.requests[1].method, 'PATCH');
    expect(adapter.requests[1].path, '/profile/');
    expect(adapter.requests[1].data, {'language': 'Luganda'});
  });

  test('uploadProfilePhoto sends multipart POST /profile/photo/ and parses avatar_url',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(
        statusCode: 200,
        body: {
          'customer_id': 'MEM001',
          'full_name': 'Member One',
          'avatar_id': 'preset_green',
          'avatar_url': 'http://10.0.2.2:8000/media/profile_pictures/abc123.webp',
          'language': 'English',
        },
      ),
    ]);
    final ds = SettingsRemoteDataSourceImpl(createDio(adapter));

    final profile = await ds.uploadProfilePhoto(
      bytes: const [0xFF, 0xD8, 0xFF, 0xE0],
      filename: 'selfie.jpg',
    );

    expect(adapter.lastRequest.method, 'POST');
    expect(adapter.lastRequest.path, '/profile/photo/');
    expect(adapter.lastRequest.data, isA<FormData>());
    expect(
      profile.avatarId,
      'http://10.0.2.2:8000/media/profile_pictures/abc123.webp',
    );
  });

  test('changePassword POSTs to /auth/change-password/ and surfaces 400 detail',
      () async {
    final adapter = QueuedMockAdapter([
      const MockHttpResponse(statusCode: 200, body: {'message': 'Password changed'}),
      const MockHttpResponse(
        statusCode: 400,
        body: {'detail': 'Current password is incorrect.'},
      ),
    ]);
    final ds = SettingsRemoteDataSourceImpl(createDio(adapter));

    await ds.changePassword(
      currentPassword: 'old',
      newPassword: 'newpassword1',
    );
    expect(adapter.requests[0].method, 'POST');
    expect(adapter.requests[0].path, '/auth/change-password/');
    expect(adapter.requests[0].data, {
      'current_password': 'old',
      'new_password': 'newpassword1',
      'confirm_password': 'newpassword1',
    });

    await expectLater(
      ds.changePassword(currentPassword: 'wrong', newPassword: 'newpassword1'),
      throwsA(
        isA<ServerException>().having(
          (e) => e.message,
          'message',
          'Current password is incorrect.',
        ),
      ),
    );
  });
}
