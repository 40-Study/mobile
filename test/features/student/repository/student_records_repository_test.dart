import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/student_attendance.dart';
import 'package:study/features/student/data/student_records_api_client.dart';
import 'package:study/features/student/repository/student_records_repository_impl.dart';

class _Adapter implements HttpClientAdapter {
  Object? body;
  int status = 200;
  bool disconnected = false;
  late RequestOptions request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    request = options;
    if (disconnected) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> grade({Object score = '8.25'}) => {
  'id': 'g1',
  'class_id': 'c1',
  'class_name': 'Math',
  'title': 'Quiz',
  'score': score,
  'max_score': '10',
  'feedback': 'Good',
  'graded_by_name': 'Teacher',
  'graded_at': '2026-11-01T10:00:00Z',
};
Map<String, Object?> attendance(String status) => {
  'id': 'a1',
  'session_id': 's1',
  'class_name': 'Math',
  'session_title': 'Algebra',
  'status': status,
  'late_minutes': 5,
  'session_start_time': '2026-11-01T07:00:00+07:00',
  'created_at': '2026-11-20T10:00:00Z',
  'note': 'Note',
};

void main() {
  group('StudentRecordsRepositoryImpl', () {
    late _Adapter adapter;
    late Dio dio;
    late StudentRecordsRepositoryImpl repository;
    setUp(() {
      adapter = _Adapter();
      dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      repository = StudentRecordsRepositoryImpl(StudentRecordsApiClient(dio));
    });
    tearDown(() => dio.close(force: true));

    for (final score in ['8.25', 8.25]) {
      test('should map decimal $score and request grades path', () async {
        adapter.body = {
          'data': [grade(score: score)],
        };
        final result = await repository.getMyGrades();
        expect(adapter.request.path, '/api/me/grades');
        expect(adapter.request.queryParameters, isEmpty);
        final item = result.valueOrNull!.single;
        expect(item.score, 8.25);
        expect(item.maxScore, 10);
        expect(item.className, 'Math');
        expect(item.feedback, 'Good');
        expect(item.gradedByName, 'Teacher');
      });
    }
    test('should request class detail and reject another class', () async {
      adapter.body = {
        'data': [grade()],
      };
      expect((await repository.getMyGrades(classId: 'c1')).isSuccess, isTrue);
      expect(adapter.request.path, '/api/me/grades/class/c1');
      // Dòng của lớp khác bị bỏ qua, không làm hỏng cả danh sách
      expect((await repository.getMyGrades(classId: 'c2')).valueOrNull, isEmpty);
    });
    test(
      'should reject malformed envelopes but skip malformed score rows',
      () async {
        adapter.body = {'data': <Object?>[]};
        expect((await repository.getMyGrades()).valueOrNull, isEmpty);
        for (final body in <Map<String, Object?>>[
          {},
          {'data': <String, Object?>{}},
        ]) {
          adapter.body = body;
          expect(
            (await repository.getMyGrades()).errorOrNull,
            isA<UnknownFailure>(),
          );
        }
        // Một dòng điểm lỗi chỉ bị bỏ, các dòng hợp lệ vẫn hiện
        adapter.body = {
          'data': [grade(score: 'NaN'), grade(score: '20'), grade()],
        };
        expect((await repository.getMyGrades()).valueOrNull, hasLength(1));
      },
    );
    for (final status in ['present', 'absent', 'late', 'excused', 'future']) {
      test(
        'should parse attendance $status with pagination and scheduled time',
        () async {
          adapter.body = {
            'data': {
              'attendances': [attendance(status)],
              'page': 2,
              'page_size': 20,
              'total': 41,
            },
          };
          final result = await repository.getMyAttendances(page: 2);
          expect(adapter.request.path, '/api/me/attendances');
          expect(adapter.request.queryParameters, {'page': 2, 'page_size': 20});
          final page = result.valueOrNull!;
          expect(page.hasMore, isTrue);
          expect(page.total, 41);
          final item = page.items.single;
          expect(
            item.status,
            StudentAttendanceStatus.values.firstWhere(
              (s) => s.name == (status == 'future' ? 'unknown' : status),
            ),
          );
          expect(item.sessionStartTime, DateTime.utc(2026, 11, 1));
          expect(item.className, 'Math');
          expect(item.sessionTitle, 'Algebra');
          expect(item.lateMinutes, 5);
        },
      );
    }
    test('should not replace missing session time with created_at', () async {
      final raw = attendance('present')..remove('session_start_time');
      adapter.body = {
        'data': {
          'attendances': [raw],
          'page': 1,
          'page_size': 20,
          'total': 1,
        },
      };
      final page = (await repository.getMyAttendances()).valueOrNull!;
      expect(page.items.single.sessionStartTime, isNull);
      expect(page.hasMore, isFalse);
    });
    test('should reject missing pagination and malformed attendance', () async {
      for (final data in <Map<String, Object?>>[
        {},
        {'attendances': <Object?>[], 'total': 0},
      ]) {
        adapter.body = {'data': data};
        expect(
          (await repository.getMyAttendances()).errorOrNull,
          isA<UnknownFailure>(),
        );
      }
      // Dòng điểm danh lỗi format bị bỏ, phân trang vẫn đúng
      adapter.body = {
        'data': {
          'attendances': [<String, Object?>{}],
          'page': 1,
          'page_size': 20,
          'total': 1,
        },
      };
      final page = (await repository.getMyAttendances()).valueOrNull!;
      expect(page.items, isEmpty);
      expect(page.total, 1);
    });
    for (final status in [401, 404]) {
      test('should map HTTP $status on all endpoints', () async {
        adapter
          ..status = status
          ..body = {'message': 'private backend detail'};
        final results = [
          await repository.getMyGrades(),
          await repository.getMyGrades(classId: 'c1'),
          await repository.getMyAttendances(),
        ];
        for (final result in results) {
          if (status == 401) {
            expect(result.errorOrNull, isA<UnauthorizedFailure>());
          } else {
            expect(
              result.errorOrNull,
              isA<ServerFailure>().having((f) => f.statusCode, 'status', 404),
            );
          }
        }
      });
    }
    test('should map connection errors on all endpoints', () async {
      adapter.disconnected = true;
      expect(
        (await repository.getMyGrades()).errorOrNull,
        isA<NetworkFailure>(),
      );
      expect(
        (await repository.getMyGrades(classId: 'c1')).errorOrNull,
        isA<NetworkFailure>(),
      );
      expect(
        (await repository.getMyAttendances()).errorOrNull,
        isA<NetworkFailure>(),
      );
    });
  });
}
