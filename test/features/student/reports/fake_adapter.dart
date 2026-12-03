import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Adapter giả: trả body/status/headers cấu hình sẵn, ghi lại request.
class FakeAdapter implements HttpClientAdapter {
  Object? body;
  int status = 200;
  Map<String, List<String>> headers = const {};
  late RequestOptions request;
  Object? sentData;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    sentData = options.data;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
        ...headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
