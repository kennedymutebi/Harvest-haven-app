import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/config/env.dart';
import 'package:harvest_haven_mobile/core/storage/secure_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._store);
  final SecureStore _store;

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _store.readToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token'; // adjust to your API
    }
    handler.next(options);
  }
}

Dio buildDio(SecureStore store) {
  final dio = Dio(BaseOptions(
    baseUrl: Env.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
    headers: {'Accept': 'application/json'},
  ));
  dio.interceptors.add(AuthInterceptor(store));
  return dio;
}