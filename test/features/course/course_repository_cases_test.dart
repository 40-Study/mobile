import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/course/repository/course_repository_impl.dart';

import '../../integration/student/support/student_it_harness.dart';

void main() {
  group('CourseRepositoryImpl', () {
    late FakeBackend backend;
    late CourseRepositoryImpl repo;

    setUp(() {
      backend = FakeBackend();
      repo = CourseRepositoryImpl(CourseApiClient(fakeDio(backend)));
    });

    test('should send catalog filters as query and drop nulls', () async {
      backend.reply('GET', '/api/courses', 200, ok(null));
      final list = await repo.getCourses(
        page: 3,
        categoryId: 'cat',
        keyword: 'toán',
        isFree: true,
      );
      expect(list, isEmpty);
      expect(backend.requests.single.queryParameters, {
        'page': 3,
        'page_size': 20,
        'category_id': 'cat',
        'keyword': 'toán',
        'is_free': true,
      });
    });

    test('should POST enroll by course id and map enrollment', () async {
      backend.reply(
        'POST',
        '/api/courses/:id/enroll',
        201,
        ok({'id': 'e1', 'course_id': 'c1', 'progress_percentage': '12.5'}),
      );
      final e = await repo.enrollCourse('c1');
      expect(backend.requests.single.uri.path, '/api/courses/c1/enroll');
      expect((e.id, e.courseId, e.progressPercentage), ('e1', 'c1', 12.5));
    });

    test('should surface enroll 409 as DioException with status', () async {
      backend.reply(
        'POST',
        '/api/courses/:id/enroll',
        409,
        err('COURSE_NOT_FOR_SALE'),
      );
      await expectLater(
        repo.enrollCourse('c1'),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'status',
            409,
          ),
        ),
      );
    });

    for (final (label, payload) in [
      (
        'list',
        [
          {'id': 'e1', 'course_id': 'c1'},
        ],
      ),
      (
        'wrapped',
        {
          'enrollments': [
            {'id': 'e1', 'course_id': 'c1'},
          ],
        },
      ),
    ]) {
      test('should parse my enrollments in $label shape', () async {
        backend.reply('GET', '/api/enrollments', 200, ok(payload));
        final items = await repo.getMyEnrollments(status: 'active');
        expect(items.single.id, 'e1');
        expect(backend.requests.single.queryParameters['status'], 'active');
      });
    }

    test('should POST certificate with course and enrollment ids', () async {
      backend.reply(
        'POST',
        '/api/certificates',
        201,
        ok({'id': 'cert', 'course_id': 'c1', 'course_name': 'Toán'}),
      );
      final cert = await repo.issueCertificate('c1', 'e1');
      expect(backend.requests.single.data, {
        'course_id': 'c1',
        'enrollment_id': 'e1',
      });
      expect(cert.courseTitle, 'Toán');
    });

    test('should load existing certificate on 409 ALREADY_ISSUED', () async {
      backend
        ..reply('POST', '/api/certificates', 409, {
          'code': 'ALREADY_ISSUED',
          'data': {'certificate_id': 'cert-9'},
        })
        ..reply('GET', '/api/certificates/:id', 200, ok({'id': 'cert-9'}));
      final cert = await repo.issueCertificate('c1', 'e1');
      expect(cert.id, 'cert-9');
    });

    test(
      'should map 404 on existing certificate GET to load failure',
      () async {
        backend
          ..reply('POST', '/api/certificates', 409, {
            'code': 'ALREADY_ISSUED',
            'data': {'certificate_id': 'gone'},
          })
          ..reply('GET', '/api/certificates/:id', 404, err('NOT_FOUND'));
        await expectLater(
          repo.issueCertificate('c1', 'e1'),
          throwsA(
            isA<DioException>().having(
              (e) => e.error,
              'error',
              isA<ServerFailure>()
                  .having((f) => f.code, 'code', 'CERTIFICATE_LOAD_FAILED')
                  .having((f) => f.statusCode, 'statusCode', 404),
            ),
          ),
        );
      },
    );

    test('should rethrow 409 without certificate id', () async {
      backend.reply('POST', '/api/certificates', 409, err('ALREADY_ISSUED'));
      await expectLater(
        repo.issueCertificate('c1', 'e1'),
        throwsA(isA<DioException>()),
      );
      expect(backend.callsTo('GET', '/api/certificates/:id'), isEmpty);
    });

    test('should parse my certificates in list and paged shapes', () async {
      backend.reply(
        'GET',
        '/api/certificates',
        200,
        ok({
          'data': [
            {'id': 'a'},
          ],
        }),
      );
      expect((await repo.getMyCertificates()).single.id, 'a');
      backend.reply(
        'GET',
        '/api/certificates',
        200,
        ok([
          {'id': 'b'},
        ]),
      );
      expect((await repo.getMyCertificates()).single.id, 'b');
    });

    test('should return lesson attachments items', () async {
      backend.reply(
        'GET',
        '/api/lessons/:id/attachments',
        200,
        ok({
          'items': [
            {
              'id': 'f1',
              'file_name': 'de-cuong.pdf',
              'url': 'https://cdn.test/a.pdf',
            },
          ],
        }),
      );
      final result = await repo.getLessonAttachments('l1');
      expect(result.when(success: (l) => l.length, failure: (_) => -1), 1);
    });

    for (final (label, setup, matcher) in [
      (
        '401',
        (FakeBackend b) => b.reply(
          'GET',
          '/api/lessons/:id/attachments',
          401,
          err('UNAUTHORIZED'),
        ),
        isA<UnauthorizedFailure>(),
      ),
      (
        'network',
        (FakeBackend b) => b.failNetwork('GET', '/api/lessons/:id/attachments'),
        isA<NetworkFailure>(),
      ),
      (
        'malformed',
        (FakeBackend b) =>
            b.reply('GET', '/api/lessons/:id/attachments', 200, ok('x')),
        isA<UnknownFailure>(),
      ),
    ]) {
      test('should map attachments $label to Failure', () async {
        setup(backend);
        final result = await repo.getLessonAttachments('l1');
        expect(result.when(success: (_) => null, failure: (f) => f), matcher);
      });
    }

    test(
      'should map review page with string rating keys and broken data',
      () async {
        backend.reply(
          'GET',
          '/api/courses/:id/reviews',
          200,
          ok({
            'data': null,
            'total': 0,
            'rating_counts': {'5': 2, 'x': 1},
          }),
        );
        final result = await repo.getCourseReviews('c1');
        final page = result.when(success: (p) => p, failure: (_) => null)!;
        expect(page.reviews, isEmpty);
        expect(page.ratingCounts, {5: 2});
      },
    );
  });
}
