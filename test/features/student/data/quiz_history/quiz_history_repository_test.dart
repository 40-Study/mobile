import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/data/quiz_history/quiz_history_repository.dart';

class _Adapter implements HttpClientAdapter {
  final calls = <RequestOptions>[];
  FutureOr<(int, Object)> Function(RequestOptions) respond = (_) =>
      (200, <String, Object>{'data': <Object>[], 'total': 0});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    final (status, data) = await respond(options);
    return ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

// Đúng dạng dto.QuizHistoryItemDTO: decimal ra chuỗi, course_* có thể vắng
Map<String, Object?> _item({
  String id = 'a1',
  String mode = 'official',
  Object? percentage = '85.5',
  bool? passed = true,
  String? completedAt = '2026-12-04T13:41:00Z',
  String? course = 'Python cơ bản',
}) => {
  'id': id,
  'user_id': 'u1',
  'quiz_id': 'q1',
  'mode': mode,
  'score': '8.5',
  'total_points': '10',
  'percentage': ?percentage,
  'is_passed': ?passed,
  'time_spent_seconds': 360,
  'started_at': '2026-12-04T13:35:00Z',
  'completed_at': ?completedAt,
  'quiz_title': 'Quiz vòng lặp',
  'lesson_id': 'l9',
  'lesson_title': 'Bài 9',
  'course_id': ?(course == null ? null : 'c1'),
  'course_title': ?course,
};

void main() {
  late _Adapter adapter;
  late QuizHistoryRepository repo;

  setUp(() {
    adapter = _Adapter();
    repo = QuizHistoryRepository(Dio()..httpClientAdapter = adapter);
  });

  test('gọi GET /api/me/quiz-history kèm page và page_size', () async {
    await repo.fetch(page: 3, pageSize: 20);

    final call = adapter.calls.single;
    expect(call.method, 'GET');
    expect(call.path, '/api/me/quiz-history');
    expect(call.queryParameters, {'page': 3, 'page_size': 20});
  });

  test('parse đủ trường, percentage dạng chuỗi lẫn số', () async {
    adapter.respond = (_) => (
      200,
      {
        'data': [
          _item(),
          _item(id: 'a2', mode: 'practice', percentage: 60, passed: false),
        ],
        'total': 2,
      },
    );

    final page = (await repo.fetch()).valueOrNull!;

    final first = page.items.first;
    expect(first.id, 'a1');
    expect(first.quizId, 'q1');
    expect(first.mode, QuizAttemptMode.official);
    expect(first.percentage, 85.5);
    expect(first.isPassed, isTrue);
    expect(first.timeSpentSeconds, 360);
    expect(first.quizTitle, 'Quiz vòng lặp');
    expect(first.lessonTitle, 'Bài 9');
    expect(first.courseTitle, 'Python cơ bản');
    expect(first.completedAt, DateTime.utc(2026, 12, 4, 13, 41));
    expect(first.isInProgress, isFalse);
    expect(page.items[1].mode, QuizAttemptMode.practice);
    expect(page.items[1].percentage, 60);
    expect(page.total, 2);
    expect(page.hasMore, isFalse);
  });

  test('lượt chưa nộp và quiz độc lập: completed_at/course vắng', () async {
    adapter.respond = (_) => (
      200,
      {
        'data': [
          _item(
            completedAt: null,
            percentage: null,
            passed: null,
            course: null,
          ),
        ],
        'total': 1,
      },
    );

    final item = (await repo.fetch()).valueOrNull!.items.single;

    expect(item.isInProgress, isTrue);
    expect(item.percentage, isNull);
    expect(item.isPassed, isNull);
    expect(item.courseTitle, isNull);
  });

  test('hasMore theo total, bỏ dòng thiếu id', () async {
    adapter.respond = (_) => (
      200,
      {
        'data': [
          _item(),
          {'quiz_id': 'q1', 'started_at': '2026-12-04T13:35:00Z'},
        ],
        'total': 45,
      },
    );

    final page = (await repo.fetch(page: 2)).valueOrNull!;

    expect(page.items, hasLength(1));
    expect(page.hasMore, isTrue);
  });

  test('body sai dạng → UnknownFailure', () async {
    adapter.respond = (_) => (200, {'data': <String, Object>{}});

    expect((await repo.fetch()).errorOrNull, isA<UnknownFailure>());
  });

  test('lỗi server → ServerFailure giữ status', () async {
    adapter.respond = (_) =>
        (500, {'message': 'Không tải được lịch sử làm quiz, vui lòng thử lại'});

    final failure = (await repo.fetch()).errorOrNull;

    expect(failure, isA<ServerFailure>());
    expect((failure! as ServerFailure).statusCode, 500);
  });
}
