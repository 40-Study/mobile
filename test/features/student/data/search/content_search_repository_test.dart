import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/search/content_search_api_client.dart';
import 'package:study/features/student/data/search/content_search_models.dart';
import 'package:study/features/student/data/search/content_search_repository.dart';

import '../../../../integration/student/support/student_it_harness.dart';

Map<String, Object?> _course(String id) => {
  'id': id,
  'slug': 'khoa-$id',
  'title': 'Khoá $id',
  'thumbnail_url': 'https://cdn.example.com/$id.png',
};

void main() {
  group('ContentSearchRepositoryImpl', () {
    late FakeBackend backend;
    late ContentSearchRepositoryImpl repo;

    setUp(() {
      backend = FakeBackend();
      final dio = fakeDio(backend);
      addTearDown(dio.close);
      repo = ContentSearchRepositoryImpl(ContentSearchApiClient(dio));
    });

    test('should send trimmed keyword/page and parse lesson hits', () async {
      backend.reply(
        'GET',
        '/api/search/lessons',
        200,
        ok({
          'data': [
            {
              'lesson_id': 'l1',
              'title': 'Biến',
              'snippet': 'Mô tả…',
              'is_preview': true,
              'section_id': 's1',
              'section_title': 'Chương 1',
              'course': _course('c1'),
            },
            // Thiếu course → bỏ
            {'lesson_id': 'l2', 'title': 'Hỏng'},
          ],
          'total': 21,
          'page': 2,
          'page_size': 20,
        }),
      );

      final result = await repo.searchLessons('  python ', page: 2);

      final q = backend
          .callsTo('GET', '/api/search/lessons')
          .single
          .queryParameters;
      expect(q['keyword'], 'python');
      expect(q['page'], 2);
      expect(q['page_size'], contentSearchPageSize);
      final page = result.valueOrNull!;
      expect(page.total, 21);
      expect(page.items, hasLength(1));
      final hit = page.items.single;
      expect(hit.lessonId, 'l1');
      expect(hit.isPreview, isTrue);
      expect(hit.sectionTitle, 'Chương 1');
      expect(hit.course.id, 'c1');
      expect(hit.course.thumbnailUrl, 'https://cdn.example.com/c1.png');
    });

    test('should parse quiz hits with and without lesson id', () async {
      backend.reply(
        'GET',
        '/api/search/quizzes',
        200,
        ok({
          'data': [
            {
              'quiz_id': 'q1',
              'title': 'A',
              'lesson_id': 'l1',
              'course': _course('c1'),
            },
            {'quiz_id': 'q2', 'title': 'B', 'course': _course('c2')},
          ],
          'total': 2,
          'page': 1,
          'page_size': 20,
        }),
      );

      final page = (await repo.searchQuizzes('quiz')).valueOrNull!;

      expect(page.items.map((q) => q.lessonId), ['l1', null]);
      expect(page.items.map((q) => q.course.id), ['c1', 'c2']);
    });

    test('should treat null data as empty page', () async {
      backend.reply(
        'GET',
        '/api/search/lessons',
        200,
        ok({'data': null, 'total': 0, 'page': 1, 'page_size': 20}),
      );
      final page = (await repo.searchLessons('x')).valueOrNull!;
      expect(page.items, isEmpty);
      expect(page.total, 0);
    });

    test(
      'should reject blank or >100 char keyword without calling API',
      () async {
        final blank = await repo.searchLessons('   ');
        final long = await repo.searchQuizzes('a' * 101);
        final edge = backend
          ..reply(
            'GET',
            '/api/search/quizzes',
            200,
            ok({'data': <Object?>[], 'total': 0, 'page': 1, 'page_size': 20}),
          );

        expect(blank.errorOrNull, ContentSearchRepositoryImpl.invalidKeyword);
        expect(long.errorOrNull, ContentSearchRepositoryImpl.invalidKeyword);
        expect(edge.callsTo('GET', '/api/search/lessons'), isEmpty);
        expect(edge.callsTo('GET', '/api/search/quizzes'), isEmpty);
        // Đúng 100 ký tự vẫn gọi
        expect((await repo.searchQuizzes('a' * 100)).isSuccess, isTrue);
      },
    );

    test('should keep ERR_VALIDATION code from backend 400', () async {
      backend.reply(
        'GET',
        '/api/search/lessons',
        400,
        err('ERR_VALIDATION', 'keyword invalid'),
      );
      final failure = (await repo.searchLessons('ok')).errorOrNull;
      expect(failure, isA<ServerFailure>());
      expect(failure!.code, 'ERR_VALIDATION');
    });
  });
}
