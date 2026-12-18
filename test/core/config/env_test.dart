import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/config/env.dart';

void main() {
  group('Env.resolveBaseUrl', () {
    test('defaults to Android emulator localhost in debug dev flavor', () {
      expect(
        Env.resolveBaseUrl(
          configuredBaseUrl: '',
          flavor: 'dev',
          isReleaseMode: false,
        ),
        'http://10.0.2.2:8000',
      );
    });

    test('strips trailing slashes from explicit BASE_URL', () {
      expect(
        Env.resolveBaseUrl(
          configuredBaseUrl: 'http://192.168.1.10:8000///',
          flavor: 'dev',
          isReleaseMode: false,
        ),
        'http://192.168.1.10:8000',
      );
    });

    test('requires explicit BASE_URL in release mode or non-dev flavors', () {
      expect(
        () => Env.resolveBaseUrl(
          configuredBaseUrl: '',
          flavor: 'dev',
          isReleaseMode: true,
        ),
        throwsStateError,
      );
      expect(
        () => Env.resolveBaseUrl(
          configuredBaseUrl: '',
          flavor: 'prod',
          isReleaseMode: false,
        ),
        throwsStateError,
      );
    });

    test('USE_FAKE_API defaults to true for tests and offline mode', () {
      expect(Env.useFakeApi, isTrue);
    });
  });

  group('Env.ensureTrailingSlash', () {
    test('adds trailing slash when missing', () {
      expect(
        Env.ensureTrailingSlash('/api/mobile/dashboard'),
        '/api/mobile/dashboard/',
      );
    });

    test('keeps existing trailing slash', () {
      expect(
        Env.ensureTrailingSlash('/api/mobile/dashboard/'),
        '/api/mobile/dashboard/',
      );
    });

    test('preserves query parameters while appending slash to path', () {
      expect(
        Env.ensureTrailingSlash('/api/mobile/savings?page=1&page_size=25'),
        '/api/mobile/savings/?page=1&page_size=25',
      );
      expect(
        Env.ensureTrailingSlash('/api/mobile/savings/?page=1'),
        '/api/mobile/savings/?page=1',
      );
    });
  });
}
