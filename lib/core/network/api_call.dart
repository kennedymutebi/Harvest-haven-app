import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';

/// Runs a Dio request and turns [DioException] into app-level exceptions,
/// preserving user-facing backend error details (`detail` / `message`).
Future<T> apiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    final detail = _extractErrorMessage(e.response?.data);
    if (e.response?.statusCode == 401) {
      throw detail != null
          ? UnauthorizedException(detail)
          : const UnauthorizedException();
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      throw const NetworkException();
    }
    throw detail != null ? ServerException(detail) : const ServerException();
  }
}

String? _extractErrorMessage(Object? data) {
  if (data is Map) {
    for (final key in const ['detail', 'message', 'error']) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
      if (value is List && value.isNotEmpty) {
        final first = value.first;
        if (first is String && first.trim().isNotEmpty) {
          return first.trim();
        }
      }
    }
    // Fallback for DRF field validation errors: { "field": ["error text"] }
    for (final entry in data.entries) {
      final value = entry.value;
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
      if (value is List && value.isNotEmpty) {
        final first = value.first;
        if (first is String && first.trim().isNotEmpty) {
          return first.trim();
        }
      }
    }
  }
  return null;
}
