import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/teacher/data/stats_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

/// Fake API: phân trang [rows] theo page_size, có thể ép size như BE.
class _PagedApi extends TeacherApi {
  _PagedApi(
    this.rows, {
    this.maxSize,
    this.withTotal = true,
    this.ignorePage = false,
    this.nested = false,
  }) : super(dio: Dio());
  final List<Map<String, dynamic>> rows;
  final int? maxSize;
  final bool withTotal;
  final bool ignorePage;
  final bool nested;
  final calls = <Map<String, dynamic>>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    calls.add({'path': path, ...?query});
    final asked = query?['page_size'] as int;
    final size = maxSize != null && asked > maxSize! ? maxSize! : asked;
    final page = ignorePage ? 1 : query?['page'] as int;
    final slice = rows.skip((page - 1) * size).take(size).toList();
    final body = <String, dynamic>{
      'data': slice,
      if (withTotal) 'total': rows.length,
      'page_size': size,
    };
    return nested ? {'data': body} : body;
  }
}

List<Map<String, dynamic>> _rows(int n) => [
  for (var i = 0; i < n; i++) {'id': 'r$i', 'title': 'Row $i'},
];

void main() {
  group('teacherAllPages', () {
    test(
      'should load every row when BE caps page size without total',
      () async {
        final api = _PagedApi(_rows(45), maxSize: 20, withTotal: false);
        final rows = await teacherAllPages(api, '/x', 'data');
        expect(rows.length, 45);
        expect(api.calls.length, 3);
      },
    );

    test('should stop when BE ignores page and repeats rows', () async {
      final api = _PagedApi(_rows(30), withTotal: false, ignorePage: true);
      final rows = await teacherAllPages(api, '/x', 'data', pageSize: 10);
      expect(rows.length, 10);
      expect(api.calls.length, 2);
    });

    test('should stop at total', () async {
      final api = _PagedApi(_rows(100));
      final rows = await teacherAllPages(api, '/x', 'data');
      expect(rows.length, 100);
      expect(api.calls.length, 1);
    });
  });

  group('teacherStatsQuizzes', () {
    test('should load quizzes beyond 50 with page_size ≤ 50', () async {
      final api = _PagedApi(_rows(70), nested: true);
      final options = await teacherStatsQuizzes(api);
      expect(options.length, 70);
      expect(api.calls.every((c) => (c['page_size'] as int) <= 50), isTrue);
    });
  });

  group('teacherStatsLiveSessions', () {
    test('should load live sessions beyond the first page', () async {
      final api = _PagedApi(_rows(130));
      final options = await teacherStatsLiveSessions(api);
      expect(options.length, 130);
      expect(options.last.title, 'Row 129');
    });
  });

  group('teacherQuizStats', () {
    test('should take max score from attempt total_points', () async {
      final stats = await teacherQuizStats(_QuizApi(withResults: true), 'q');
      expect(stats.averageScore, 2);
      expect(stats.maxScore, 10);
    });

    test('should keep raw average when results fail', () async {
      final stats = await teacherQuizStats(_QuizApi(withResults: false), 'q');
      expect(stats.averageScore, 2);
      expect(stats.maxScore, isNull);
    });
  });
}

/// Fake quiz API: statistics trả điểm thô, results trả total_points.
class _QuizApi extends TeacherApi {
  _QuizApi({required this.withResults}) : super(dio: Dio());
  final bool withResults;

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path.endsWith('/statistics')) {
      return {
        'data': {'title': 'Quiz', 'total_attempts': 3, 'average_score': '2'},
      };
    }
    if (path.endsWith('/question-stats')) {
      return {
        'data': {'items': <dynamic>[]},
      };
    }
    if (!withResults) throw Exception('forbidden');
    return {
      'data': {
        'attempts': [
          {'id': 'a1', 'score': '2', 'total_points': '10'},
        ],
      },
    };
  }
}
