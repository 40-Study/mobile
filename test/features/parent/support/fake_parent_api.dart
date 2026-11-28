import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';

/// Response giả: status + body JSON.
typedef FakeReply = ({int status, Object? body});

/// Dio adapter giả: ghi lại request để kiểm path/query của Retrofit client thật.
class FakeParentAdapter implements HttpClientAdapter {
  FakeParentAdapter(this.handler);

  final FakeReply Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = handler(options);
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Client Retrofit thật trỏ vào adapter giả.
ParentHomeApiClient fakeParentApi(FakeParentAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = adapter;
  return ParentHomeApiClient(dio);
}

FakeReply ok(Object? data) =>
    (status: 200, body: {'message': 'success', 'data': data});

FakeReply error(int status, String code) =>
    (status: status, body: {'code': code, 'message': code});
