import 'package:flutter/foundation.dart';

/// Build-time environment & flavor configuration.
///
/// Configure via `--dart-define`:
/// - `USE_FAKE_API=false` (defaults to `true` so tests & offline dev use fakes)
/// - `BASE_URL=http://10.0.2.2:8000` (overrides flavor default)
/// - `FLAVOR=dev|staging|prod` (defaults to `dev`)
class Env {
  Env._();

  static const String debugDefaultBaseUrl = 'http://10.0.2.2:8000';

  static const String _rawBaseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: '',
  );

  static const String flavor = String.fromEnvironment(
    'FLAVOR',
    defaultValue: 'dev',
  );

  /// `true` = fake datasources (default for tests & offline development).
  /// Pass `--dart-define=USE_FAKE_API=false` to talk to the real Django API.
  static const bool useFakeApi = bool.fromEnvironment(
    'USE_FAKE_API',
    defaultValue: true,
  );

  /// Resolved backend origin without a trailing slash (e.g. `http://10.0.2.2:8000`).
  static String get baseUrl => resolveBaseUrl(
        configuredBaseUrl: _rawBaseUrl,
        flavor: flavor,
        isReleaseMode: kReleaseMode,
      );

  /// Pure helper for resolving and normalizing the API base URL.
  static String resolveBaseUrl({
    String? configuredBaseUrl,
    String flavor = 'dev',
    bool isReleaseMode = false,
  }) {
    final explicit = (configuredBaseUrl ?? '').trim();
    if (explicit.isNotEmpty) {
      return _stripTrailingSlashes(explicit);
    }

    final normalizedFlavor = flavor.trim().toLowerCase();
    if (!isReleaseMode && (normalizedFlavor.isEmpty || normalizedFlavor == 'dev')) {
      return debugDefaultBaseUrl;
    }

    throw StateError(
      'BASE_URL must be provided via --dart-define=BASE_URL=... '
      'for flavor="$flavor" (release=$isReleaseMode).',
    );
  }

  /// Ensures Django API paths always end with a trailing slash while keeping
  /// any query string intact.
  static String ensureTrailingSlash(String path) {
    if (path.isEmpty) return '/';
    final qIdx = path.indexOf('?');
    final basePath = qIdx == -1 ? path : path.substring(0, qIdx);
    final query = qIdx == -1 ? '' : path.substring(qIdx);
    final withSlash = basePath.endsWith('/') ? basePath : '$basePath/';
    return '$withSlash$query';
  }

  static String _stripTrailingSlashes(String value) {
    var result = value;
    while (result.endsWith('/') && result.length > 1) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }
}
