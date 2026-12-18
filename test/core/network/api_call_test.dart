import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/network/api_call.dart';

DioException _dioError(
  DioExceptionType type, {
  int? status,
  Object? data,
}) {
  final options = RequestOptions(path: '/');
  return DioException(
    requestOptions: options,
    type: type,
    response: status == null
        ? null
        : Response<dynamic>(
            requestOptions: options,
            statusCode: status,
            data: data,
          ),
  );
}

void main() {
  test('returns the value when the call works', () async {
    expect(await apiCall<int>(() async => 7), 7);
  });

  test('401 becomes UnauthorizedException preserving detail', () async {
    await expectLater(
      apiCall<int>(() async =>
          throw _dioError(DioExceptionType.badResponse, status: 401)),
      throwsA(isA<UnauthorizedException>()),
    );
    await expectLater(
      apiCall<int>(
        () async => throw _dioError(
          DioExceptionType.badResponse,
          status: 401,
          data: {'detail': 'Invalid credentials'},
        ),
      ),
      throwsA(
        isA<UnauthorizedException>()
            .having((e) => e.message, 'message', 'Invalid credentials'),
      ),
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

  test('anything else becomes ServerException preserving detail', () async {
    await expectLater(
      apiCall<int>(() async =>
          throw _dioError(DioExceptionType.badResponse, status: 500)),
      throwsA(isA<ServerException>()),
    );
    await expectLater(
      apiCall<int>(
        () async => throw _dioError(
          DioExceptionType.badResponse,
          status: 400,
          data: {'detail': 'Activation code expired.'},
        ),
      ),
      throwsA(
        isA<ServerException>()
            .having((e) => e.message, 'message', 'Activation code expired.'),
      ),
    );
  });
}
