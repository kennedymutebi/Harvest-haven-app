import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';

/// Runs a Dio request and turns DioException into our own exceptions.
Future<T> apiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    if (e.response?.statusCode == 401) throw const UnauthorizedException();
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      throw const NetworkException();
    }
    throw const ServerException();
  }
}