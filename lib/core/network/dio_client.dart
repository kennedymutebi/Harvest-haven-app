import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/config/env.dart';
import 'package:harvest_haven_mobile/core/network/auth_session_events.dart';
import 'package:harvest_haven_mobile/core/storage/secure_storage.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';

/// Ensures every outgoing request path has a trailing slash for Django REST
/// Framework compatibility (prevents 301 APPEND_SLASH redirects dropping POST bodies).
class TrailingSlashInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.path = Env.ensureTrailingSlash(options.path);
    handler.next(options);
  }
}

/// Attaches `Authorization: Bearer <token>` on authenticated requests and
/// handles HTTP 401 by refreshing the access token once via
/// `POST /auth/token/refresh/`, retrying the original request, or clearing
/// tokens and emitting a session-expired logout event if refresh fails.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(
    this._store, {
    required Dio dio,
    AuthSessionEvents? sessionEvents,
  })  : _dio = dio,
        _sessionEvents = sessionEvents;

  final SecureStore _store;
  final Dio _dio;
  final AuthSessionEvents? _sessionEvents;

  Future<String?>? _refreshInFlight;

  static const _retryKey = '_auth_retried';
  static const _publicAuthSuffixes = <String>[
    '/auth/login/',
    '/auth/register/',
    '/auth/token/refresh/',
    '/auth/forgot-password/',
    '/auth/verify-code/',
    '/auth/reset-password/',
  ];

  static bool _isPublicAuthPath(String path) {
    final clean = path.split('?').first;
    final normalized = clean.endsWith('/') ? clean : '$clean/';
    return _publicAuthSuffixes.any(normalized.endsWith);
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublicAuthPath(options.path)) {
      final token = await _store.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    final requestOptions = err.requestOptions;
    if (_isPublicAuthPath(requestOptions.path)) {
      return handler.next(err);
    }

    // Already retried once after a refresh -> force logout.
    if (requestOptions.extra[_retryKey] == true) {
      await _forceLogout();
      return handler.next(err);
    }

    final newAccessToken = await _refreshAccessToken();
    if (newAccessToken == null || newAccessToken.isEmpty) {
      await _forceLogout();
      return handler.next(err);
    }

    // Retry the failed request once with the refreshed bearer token.
    try {
      final retryOptions = requestOptions.copyWith(
        headers: {
          ...requestOptions.headers,
          'Authorization': 'Bearer $newAccessToken',
        },
        extra: {
          ...requestOptions.extra,
          _retryKey: true,
        },
      );
      final response = await _dio.fetch<dynamic>(retryOptions);
      return handler.resolve(response);
    } on DioException catch (retryErr) {
      if (retryErr.response?.statusCode == 401) {
        await _forceLogout();
      }
      return handler.next(retryErr);
    }
  }

  Future<String?> _refreshAccessToken() async {
    if (_refreshInFlight != null) {
      return _refreshInFlight;
    }

    final future = _performRefresh();
    _refreshInFlight = future;
    try {
      return await future;
    } finally {
      _refreshInFlight = null;
    }
  }

  Future<String?> _performRefresh() async {
    final refreshToken = await _store.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      return null;
    }

    // Use a clean Dio instance sharing the baseUrl & HttpClientAdapter so
    // refresh calls bypass AuthInterceptor (no infinite recursion) while still
    // working with mocked HttpClientAdapter in tests.
    final refreshDio = Dio(
      BaseOptions(
        baseUrl: _dio.options.baseUrl,
        connectTimeout: _dio.options.connectTimeout,
        receiveTimeout: _dio.options.receiveTimeout,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    )..httpClientAdapter = _dio.httpClientAdapter;

    try {
      final res = await refreshDio.post<dynamic>(
        '/auth/token/refresh/',
        data: {'refresh': refreshToken},
      );
      final data = JsonParsers.asMap(res.data);
      final newAccess = JsonParsers.parseNullableString(
        data['access'] ?? data['token'],
        emptyAsNull: true,
      );
      final newRefresh = JsonParsers.parseNullableString(
        data['refresh'],
        emptyAsNull: true,
      );
      if (newAccess == null) {
        return null;
      }
      await _store.saveToken(newAccess);
      if (newRefresh != null) {
        await _store.saveRefreshToken(newRefresh);
      }
      _sessionEvents?.notifyTokenRefreshed(newAccess);
      return newAccess;
    } catch (_) {
      return null;
    }
  }

  Future<void> _forceLogout() async {
    await _store.clear();
    _sessionEvents?.notifySessionExpired();
  }
}

Dio buildDio(
  SecureStore store, {
  String? baseUrl,
  AuthSessionEvents? sessionEvents,
}) {
  final resolvedBaseUrl = baseUrl != null
      ? Env.resolveBaseUrl(configuredBaseUrl: baseUrl)
      : Env.baseUrl;
  final dio = Dio(BaseOptions(
    baseUrl: resolvedBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
    headers: const {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
  ));
  dio.interceptors.addAll([
    TrailingSlashInterceptor(),
    AuthInterceptor(
      store,
      dio: dio,
      sessionEvents: sessionEvents,
    ),
  ]);
  return dio;
}
