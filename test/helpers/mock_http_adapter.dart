import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Recorded outgoing request captured by [QueuedMockAdapter].
class RecordedRequest {
  const RecordedRequest({
    required this.method,
    required this.path,
    required this.uri,
    required this.queryParameters,
    required this.headers,
    required this.data,
  });

  final String method;
  final String path;
  final Uri uri;
  final Map<String, dynamic> queryParameters;
  final Map<String, dynamic> headers;
  final dynamic data;
}

/// Mocked HTTP response queued for [QueuedMockAdapter].
class MockHttpResponse {
  const MockHttpResponse({
    this.statusCode = 200,
    this.body,
    this.headers = const {},
  });

  final int statusCode;
  final Object? body;
  final Map<String, List<String>> headers;
}

/// Deterministic in-memory [HttpClientAdapter] for mocked-Dio unit tests.
/// Never touches the network.
class QueuedMockAdapter implements HttpClientAdapter {
  QueuedMockAdapter(
    List<MockHttpResponse> responses, {
    MockHttpResponse Function(RequestOptions options)? handler,
  })  : _responses = List<MockHttpResponse>.from(responses),
        _handler = handler;

  final List<MockHttpResponse> _responses;
  final MockHttpResponse Function(RequestOptions options)? _handler;
  final List<RecordedRequest> requests = [];

  RecordedRequest get lastRequest => requests.last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(
      RecordedRequest(
        method: options.method,
        path: options.path,
        uri: options.uri,
        queryParameters: Map<String, dynamic>.from(options.queryParameters),
        headers: Map<String, dynamic>.from(options.headers),
        data: options.data,
      ),
    );

    final mock = _handler != null
        ? _handler(options)
        : (_responses.isNotEmpty
            ? _responses.removeAt(0)
            : const MockHttpResponse(statusCode: 500, body: {'detail': 'No mock response queued'}));

    final encoded = mock.body == null
        ? ''
        : (mock.body is String ? mock.body as String : jsonEncode(mock.body));

    return ResponseBody.fromString(
      encoded,
      mock.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        ...mock.headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
