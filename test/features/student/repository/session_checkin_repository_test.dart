import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/repository/session_checkin_repository.dart';

/// Trả trang /api/me/attendances theo query page (shape GetMyAttendances)
class _PagedAdapter implements HttpClientAdapter {
  _PagedAdapter(this.pages, this.total);

  final Map<int, List<Map<String, dynamic>>> pages;
  final int total;
  final requested = <int>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final page = int.parse(options.uri.queryParameters['page']!);
    requested.add(page);
    return ResponseBody.fromString(
      jsonEncode({
        'data': {
          'attendances': pages[page] ?? const [],
          'total': total,
          'page': page,
          'page_size': 50,
        },
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

List<Map<String, dynamic>> _page(int from, String date) => [
  for (var i = 0; i < 50; i++)
    {
      'session_id': 's${from + i}',
      'status': 'present',
      'session_start_time': '${date}T12:00:00Z',
    },
];

SessionCheckInRepositoryImpl _repo(_PagedAdapter adapter) =>
    SessionCheckInRepositoryImpl(
      Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter,
    );

void main() {
  group('SessionCheckInRepositoryImpl.getMyAttendance', () {
    test(
      'should page past the newest 50 records to find the session',
      () async {
        final adapter = _PagedAdapter({
          1: _page(0, '2026-12-03'),
          2: [
            ..._page(50, '2026-11-20').take(10),
            {
              'session_id': 'old',
              'status': 'present',
              'check_in_time': '2026-11-19T12:03:00Z',
              'session_start_time': '2026-11-19T12:00:00Z',
            },
          ],
        }, 61);

        final result = await _repo(
          adapter,
        ).getMyAttendance('old', sessionDate: DateTime(2026, 11, 19));

        expect(result.valueOrNull?.sessionId, 'old');
        expect(adapter.requested, [1, 2]);
      },
    );

    test('should stop once pages are older than the session date', () async {
      final adapter = _PagedAdapter({
        1: _page(0, '2026-12-03'),
        2: _page(50, '2026-11-01'),
        3: _page(100, '2026-10-01'),
      }, 500);

      final result = await _repo(
        adapter,
      ).getMyAttendance('missing', sessionDate: DateTime(2026, 11, 20));

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, isNull);
      expect(adapter.requested, [1, 2]);
    });

    test('should cap pagination when date is unknown', () async {
      final adapter = _PagedAdapter({
        for (var p = 1; p <= 20; p++) p: _page(p * 50, '2026-12-03'),
      }, 5000);

      await _repo(adapter).getMyAttendance('missing');

      expect(adapter.requested.length, 10);
    });
  });
}
