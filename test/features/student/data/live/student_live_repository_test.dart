import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/live/student_live_errors.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';

class _Reply {
  const _Reply(this.status, this.body);
  final int status;
  final Object? body;
}

class _Adapter implements HttpClientAdapter {
  final routes = <String, _Reply>{};
  final requests = <RequestOptions>[];
  bool disconnected = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    requests.add(options);
    if (disconnected) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    final reply =
        routes['${options.method} ${options.path}'] ??
        const _Reply(404, {'error': 'route not found'});
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _id = '6f1c2b8e-0000-4000-8000-000000000001';

void main() {
  group('StudentLiveRepositoryImpl', () {
    late _Adapter adapter;
    late Dio dio;
    late StudentLiveRepositoryImpl repository;

    setUp(() {
      adapter = _Adapter();
      dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      repository = StudentLiveRepositoryImpl(dio);
    });
    tearDown(() => dio.close(force: true));

    test('should parse session detail from data envelope', () async {
      adapter.routes['GET /api/livestream/$_id'] = const _Reply(200, {
        'data': {
          'id': _id,
          'title': 'Toán 10',
          'status': 'live',
          'class_id': 'c1',
          'scheduled_at': '2026-11-30T08:00:00Z',
        },
      });

      final result = await repository.getSession(_id);

      final session = result.valueOrNull!;
      expect(session.title, 'Toán 10');
      expect(session.isLive, isTrue);
      expect(session.classId, 'c1');
      expect(session.scheduledAt, DateTime.utc(2026, 11, 30, 8).toLocal());
    });

    test('should join without name and parse token + user_name', () async {
      adapter.routes['POST /api/livestream/$_id/join'] = const _Reply(200, {
        'message': 'Joined session',
        'data': {
          'token': 'jwt-token',
          'server_url': 'wss://live.example.test',
          'room_name': 'room-1',
          'role': 'student',
          'user_name': 'Nguyễn An',
        },
      });

      final result = await repository.join(_id);

      final info = result.valueOrNull!;
      expect(info.token, 'jwt-token');
      expect(info.serverUrl, 'wss://live.example.test');
      expect(info.roomName, 'room-1');
      expect(info.userName, 'Nguyễn An');
      expect(info.toString(), isNot(contains('jwt-token')));
      // Server lấy tên từ hồ sơ → không còn gọi /auth/me, không gửi `name`
      expect(adapter.requests, hasLength(1));
      final join = adapter.requests.single;
      expect(join.path, '/api/livestream/$_id/join');
      expect(join.data, isEmpty);
    });

    test('should fail when join response misses server_url', () async {
      adapter.routes['POST /api/livestream/$_id/join'] = const _Reply(200, {
        'data': {'token': 'jwt-token'},
      });

      final failure = (await repository.join(_id)).errorOrNull;

      expect(
        (failure! as ServerFailure).code,
        StudentLiveErrorCodes.invalidResponse,
      );
    });

    final cases = <String, (_Reply, StudentLiveErrorKind)>{
      // Chuỗi `error` cũ không còn được đoán: thiếu `code` thì không rõ lỗi
      'legacy not live text (500)': (
        const _Reply(500, {'error': 'session is not live'}),
        StudentLiveErrorKind.unknown,
      ),
      'conflict without code (409)': (
        const _Reply(409, {'error': 'conflict'}),
        StudentLiveErrorKind.notStarted,
      ),
      'not member (403)': (
        const _Reply(403, {
          'message': 'NOT_SESSION_MEMBER',
          'error': 'forbidden: not a member of this session',
        }),
        StudentLiveErrorKind.notMember,
      ),
      'kicked (403)': (
        const _Reply(403, {
          'message': 'KICKED',
          'error': 'forbidden: kicked from this session',
        }),
        StudentLiveErrorKind.kicked,
      ),
      'unavailable (503)': (
        const _Reply(503, {'code': 'ERR_LIVE_UNAVAILABLE', 'message': 'x'}),
        StudentLiveErrorKind.unavailable,
      ),
      'not found (404)': (
        const _Reply(404, {'error': 'session not found'}),
        StudentLiveErrorKind.notFound,
      ),
      'SESSION_NOT_LIVE (409)': (
        const _Reply(409, {
          'code': 'SESSION_NOT_LIVE',
          'error': 'session is not live',
        }),
        StudentLiveErrorKind.notStarted,
      ),
      'SESSION_ENDED (409)': (
        const _Reply(409, {
          'code': 'SESSION_ENDED',
          'error': 'session has ended',
        }),
        StudentLiveErrorKind.ended,
      ),
      'SESSION_CANCELLED (409)': (
        const _Reply(409, {
          'code': 'SESSION_CANCELLED',
          'error': 'session was cancelled',
        }),
        StudentLiveErrorKind.cancelled,
      ),
      'SESSION_FULL (409)': (
        const _Reply(409, {'code': 'SESSION_FULL', 'error': 'session is full'}),
        StudentLiveErrorKind.full,
      ),
      'ERR_NOT_FOUND (404)': (
        const _Reply(404, {
          'code': 'ERR_NOT_FOUND',
          'message': 'Không tìm thấy buổi học.',
        }),
        StudentLiveErrorKind.notFound,
      ),
      'other 500': (
        const _Reply(500, {'error': 'boom'}),
        StudentLiveErrorKind.unknown,
      ),
    };
    for (final MapEntry(key: name, :value) in cases.entries) {
      test('should map join error $name', () async {
        adapter.routes['POST /api/livestream/$_id/join'] = value.$1;

        final failure = (await repository.join(_id)).errorOrNull!;

        expect(studentLiveErrorKindOf(failure), value.$2);
      });
    }

    test('should map recordings and keep only https completed links', () async {
      adapter.routes['GET /api/livestream/$_id/recordings'] = const _Reply(
        200,
        {
          'message': 'success',
          'data': [
            {
              'id': 'r3',
              'status': 'completed',
              'started_at': '2026-12-01T02:00:00Z',
              'ended_at': '2026-12-01T03:00:00Z',
              'duration_seconds': 3600,
              'playback_url': 'https://minio.test/r3.mp4?sig=1',
            },
            {
              'id': 'r2',
              'status': 'completed',
              'playback_url': 'ftp://minio.test/r2.mp4',
            },
            {
              'id': 'r1',
              'status': 'active',
              'playback_url': 'https://minio.test/r1.mp4',
            },
            {'status': 'failed'},
          ],
        },
      );

      final items = (await repository.getRecordings(_id)).valueOrNull!;

      expect(items.map((r) => r.id), ['r3', 'r2', 'r1']);
      expect(items[0].canPlay, isTrue);
      expect(items[0].durationSeconds, 3600);
      expect(items[0].startedAt, DateTime.utc(2026, 12, 1, 2).toLocal());
      // http bị bỏ; bản ghi chưa xong không lấy link
      expect(items[1].playbackUrl, isNull);
      expect(items[2].playbackUrl, isNull);
      expect(items[2].status.name, 'active');
    });

    test('should map recordings 403 not member', () async {
      adapter.routes['GET /api/livestream/$_id/recordings'] = const _Reply(
        403,
        {'message': 'NOT_SESSION_MEMBER', 'error': 'forbidden'},
      );

      final failure = (await repository.getRecordings(_id)).errorOrNull!;

      expect(studentLiveErrorKindOf(failure), StudentLiveErrorKind.notMember);
    });

    test('should map 401 to UnauthorizedFailure', () async {
      adapter.routes['GET /api/livestream/$_id'] = const _Reply(401, {
        'message': 'Unauthorized',
      });

      final failure = (await repository.getSession(_id)).errorOrNull;

      expect(failure, isA<UnauthorizedFailure>());
    });

    test('should map connection error to NetworkFailure', () async {
      adapter.disconnected = true;

      final failure = (await repository.join(_id)).errorOrNull;

      expect(failure, isA<NetworkFailure>());
    });

    test('should query live sessions with paging and skip bad items', () async {
      adapter.routes['GET /api/livestream'] = const _Reply(200, {
        'data': [
          {'id': 's1', 'title': 'A', 'status': 'live'},
          {'title': 'missing id', 'status': 'live'},
          {'id': 's2', 'title': 'B', 'status': 'ended'},
        ],
        'total': 45,
        'page': 2,
        'page_size': 20,
      });

      final page = (await repository.getLiveSessions(page: 2)).valueOrNull!;

      expect(adapter.requests.last.queryParameters, {
        'status': 'live',
        'page': 2,
        'page_size': 20,
      });
      expect(page.items.map((e) => e.id), ['s1']);
      expect(page.hasMore, isTrue);
    });

    test('should post leave for the session', () async {
      adapter.routes['POST /api/livestream/$_id/leave'] = const _Reply(200, {
        'message': 'Left session',
      });

      final result = await repository.leave(_id);

      expect(result.isSuccess, isTrue);
      expect(adapter.requests.single.path, '/api/livestream/$_id/leave');
    });
  });
}
