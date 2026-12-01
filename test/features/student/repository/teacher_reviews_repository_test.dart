import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/teacher_review.dart';
import 'package:study/features/student/data/teacher_profile_api_client.dart';
import 'package:study/features/student/repository/teacher_profile_repository_impl.dart';

import '../../../integration/student/support/student_it_harness.dart';

const _teacher = '11111111-1111-4111-8111-111111111111';

void main() {
  group('TeacherProfileRepositoryImpl.getReviews', () {
    late FakeBackend backend;
    late TeacherProfileRepositoryImpl repo;

    setUp(() {
      backend = FakeBackend();
      final dio = fakeDio(backend);
      addTearDown(dio.close);
      repo = TeacherProfileRepositoryImpl(TeacherProfileApiClient(dio));
    });

    test('should send page params and parse reviews with course', () async {
      backend.reply(
        'GET',
        '/api/teachers/$_teacher/reviews',
        200,
        ok({
          'data': [
            {
              'id': 'r1',
              'user_id': 'u1',
              'user_name': 'An',
              'avatar_url': 'https://cdn.example.com/a.png',
              'course_id': 'c1',
              'rating': 5,
              'comment': 'Hay',
              'helpful_count': 2,
              'created_at': '2026-11-30T10:00:00Z',
              'course': {'id': 'c1', 'title': 'Python', 'slug': 'python'},
            },
            {
              'id': 'r2',
              'user_id': anonymousAuthorId,
              'user_name': 'Học viên ẩn danh',
              'avatar_url': 'https://leak.example.com/x.png',
              'rating': 4,
              'course': {'id': 'c2', 'title': 'Go', 'slug': 'go'},
            },
          ],
          'total': 37,
          'page': 2,
          'page_size': 10,
          'average_rating': 4.62,
        }),
      );

      final result = await repo.getReviews(_teacher, page: 2);

      final q = backend
          .callsTo('GET', '/api/teachers/$_teacher/reviews')
          .single
          .queryParameters;
      expect(q['page'], 2);
      expect(q['page_size'], 10);
      final page = result.valueOrNull!;
      expect(page.total, 37);
      expect(page.averageRating, 4.62);
      final named = page.reviews.first;
      expect(named.userId, 'u1');
      expect(named.courseTitle, 'Python');
      expect(named.courseId, 'c1');
      expect(named.helpfulCount, 2);
      // Ẩn danh: id rỗng, không avatar dù server lỡ gửi
      final anon = page.reviews.last;
      expect(anon.isAnonymous, isTrue);
      expect(anon.userId, isEmpty);
      expect(anon.avatarUrl, isNull);
      expect(anon.userName, 'Học viên ẩn danh');
    });

    test('should not call API for empty id', () async {
      final result = await repo.getReviews('  ');
      expect(result.errorOrNull, const ServerFailure(statusCode: 404));
      expect(backend.requests, isEmpty);
    });

    test('should map 404 not-a-teacher', () async {
      backend.reply(
        'GET',
        '/api/teachers/$_teacher/reviews',
        404,
        err('ERR_NOT_FOUND'),
      );
      final failure = (await repo.getReviews(_teacher)).errorOrNull;
      expect(failure, isA<ServerFailure>());
      expect((failure! as ServerFailure).statusCode, 404);
    });
  });
}
