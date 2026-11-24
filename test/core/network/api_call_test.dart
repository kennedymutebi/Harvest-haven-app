import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/network/api_call.dart';

DioException _dioError(DioExceptionType type, {int? status}) {
  final options = RequestOptions(path: '/');
  return DioException(
    requestOptions: options,
    type: type,
    response: status == null
        ? null
        : Response<dynamic>(requestOptions: options, statusCode: status),
  );
}

void main() {
  test('returns the value when the call works', () async {
    expect(await apiCall<int>(() async => 7), 7);
  });

  test('401 becomes UnauthorizedException', () async {
    await expectLater(
      apiCall<int>(() async =>
          throw _dioError(DioExceptionType.badResponse, status: 401)),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  test('connection problems become NetworkException', () async {
    await expectLater(
      apiCall<int>(
          () async => throw _dioError(DioExceptionType.connectionError)),
      throwsA(isA<NetworkException>()),
    );
    await expectLater(
      apiCall<int>(
          () async => throw _dioError(DioExceptionType.connectionTimeout)),
      throwsA(isA<NetworkException>()),
    );
  });

  test('anything else becomes ServerException', () async {
    await expectLater(
      apiCall<int>(() async =>
          throw _dioError(DioExceptionType.badResponse, status: 500)),
      throwsA(isA<ServerException>()),
    );
  });
}