import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/repository/family_insights_repository_impl.dart';
import 'package:study/features/parent/repository/parent_home_repository_impl.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';

import '../support/fake_parent_api.dart';

const _child = 'child-1';
const _base = '/api/parent/children/$_child';

Map<String, dynamic> _assignmentDetail({Map<String, dynamic>? submission}) => {
  'id': 'asg-7',
  'title': 'Bài tập vòng lặp',
  'description': 'In bảng cửu chương từ 1 đến 9',
  'due_date': '2026-11-20T10:00:00Z',
  'attachments': [
    {'name': 'de-bai.pdf', 'url': 'https://files.test/de-bai.pdf'},
  ],
  'class_id': 'cls-1',
  'class_name': 'Python cơ bản',
  'teacher_name': 'Cô Hoa',
  'status': 'completed',
  'submission': submission,
};

Map<String, dynamic> _course(String id, {Object? price, Object? discount}) => {
  'id': id,
  'instructor_id': 'gv-$id',
  'title': 'Khóa $id',
  'short_description': 'Mô tả $id',
  'level': 'beginner',
  'price': price ?? '450000',
  'discount_price': ?discount,
  'total_lessons': 12,
  'total_duration_minutes': 300,
  'total_students': 40,
  'average_rating': '4.5',
  'total_reviews': 8,
  'is_free': false,
  'instructor': {'id': 'gv-$id', 'name': 'Thầy $id'},
  'category': {'id': 'cat-1', 'name': 'Lập trình'},
  'objectives': ['Hiểu vòng lặp'],
  'reason': 'Cùng chủ đề Lập trình với khoá con đang học.',
};

void main() {
  group('ParentLearningRepositoryImpl', () {
    late FakeParentAdapter adapter;
    late FakeReply Function(RequestOptions) reply;

    setUp(() {
      reply = (_) => error(500, 'unexpected');
      adapter = FakeParentAdapter((o) => reply(o));
    });

    ParentLearningRepositoryImpl repo({bool preview = false}) =>
        ParentLearningRepositoryImpl(
          apiClient: fakeParentApi(adapter),
          enablePreviewFallback: preview,
        );

    group('GET /assignments/:assignmentId', () {
      test('should call detail route and map real fields', () async {
        reply = (_) => ok(
          _assignmentDetail(
            submission: {
              'status': 'accepted',
              'submitted_at': '2026-11-19T08:00:00Z',
              'score': 8.5,
              'max_score': 10,
              'feedback': 'Làm tốt',
              'graded_at': '2026-11-19T09:00:00Z',
            },
          ),
        );

        final detail = (await repo(
          preview: true,
        ).getHomeworkDetail('asg-7', childId: _child))!;

        expect(adapter.requests.single.path, '$_base/assignments/asg-7');
        expect(detail.description, 'In bảng cửu chương từ 1 đến 9');
        expect(detail.teacherName, 'Cô Hoa');
        expect(detail.subjectName, 'Python cơ bản');
        expect(detail.attachments, ['de-bai.pdf']);
        expect(detail.score, 8.5);
        expect(detail.maxScore, 10);
        expect(detail.teacherFeedback, 'Làm tốt');
        expect(detail.status, ParentHomeworkStatus.completed);
        expect(detail.hasSubmission, isTrue);
        expect(detail.isPreview, isFalse);
      });

      test('should keep score null when not graded', () async {
        reply = (_) => ok(
          _assignmentDetail(
            submission: {
              'status': 'pending',
              'submitted_at': '2026-11-19T08:00:00Z',
              'score': null,
              'max_score': null,
              'feedback': null,
              'graded_at': null,
            },
          )..['status'] = 'in_progress',
        );

        final detail = (await repo().getHomeworkDetail(
          'asg-7',
          childId: _child,
        ))!;

        expect(detail.score, isNull);
        expect(detail.teacherFeedback, isNull);
        expect(detail.lastSubmittedAt, DateTime.parse('2026-11-19T08:00:00Z'));
      });

      test('should return null on 404', () async {
        reply = (_) => error(404, 'ERR_NOT_FOUND');

        expect(
          await repo().getHomeworkDetail('asg-7', childId: _child),
          isNull,
        );
      });

      test('should rethrow 403 instead of fake detail', () async {
        reply = (_) => error(403, 'ERR_CHILD_PERMISSION_DENIED');

        await expectLater(
          repo(preview: true).getHomeworkDetail('asg-7', childId: _child),
          throwsA(
            isA<DioException>().having(
              (e) => e.response?.statusCode,
              'status',
              403,
            ),
          ),
        );
      });
    });

    group('GET /classes', () {
      test('should use classes total and names for hub card', () async {
        reply = (o) {
          if (o.path == '/api/me/children') {
            return ok([
              {'id': _child, 'username': 'an', 'full_name': 'An'},
            ]);
          }
          if (o.path == '$_base/classes') {
            return ok({
              'items': [
                {
                  'id': 'cls-1',
                  'name': 'Python cơ bản',
                  'teacher_name': 'Cô Hoa',
                  'instructor_id': 'gv-1',
                  'schedule_summary': 'T2, T4 · 19:00–20:30',
                  'status': 'active',
                },
              ],
              'total': 1,
              'page': 1,
              'page_size': 50,
            });
          }
          if (o.path == '$_base/courses') {
            return ok({'courses': const <Object>[], 'total': 4});
          }
          return ok({
            'assignments': const <Object>[],
            'stats': const <String, Object>{},
          });
        };

        final hub = (await repo().getAllLearningHubData())[_child]!;

        final classReq = adapter.requests.firstWhere(
          (r) => r.path == '$_base/classes',
        );
        expect(classReq.queryParameters, {'page': 1, 'page_size': 50});
        // 1 lớp thật, không phải 4 khóa ghi danh
        expect(hub.activeClassCount, 1);
        expect(hub.activeClassNames, ['Python cơ bản']);
        expect(hub.classes.single.scheduleSummary, 'T2, T4 · 19:00–20:30');
      });
    });

    group('GET /classes/:classId', () {
      Map<String, dynamic> classJson() => {
        'id': 'cls-1',
        'name': 'Python cơ bản',
        'course_id': null,
        'status': 'active',
        'teacher': {
          'instructor_id': 'gv-1',
          'name': 'Nguyễn Thị Hoa',
          'avatar_url': null,
        },
        'sessions': [
          {
            'id': 's1',
            'title': 'Buổi 1',
            'start_time': '2026-11-01T12:00:00Z',
            'end_time': '2026-11-01T13:30:00Z',
            'status': 'completed',
            'attendance_status': 'present',
          },
          {
            'id': 's2',
            'title': 'Buổi 2',
            'start_time': '2026-11-03T12:00:00Z',
            'end_time': '2026-11-03T13:30:00Z',
            'status': 'completed',
            'attendance_status': 'absent',
          },
          {
            'id': 's3',
            'title': 'Buổi 3',
            'start_time': '2099-11-05T12:00:00Z',
            'end_time': '2099-11-05T13:30:00Z',
            'status': 'scheduled',
            'attendance_status': null,
          },
          {
            'id': 's5',
            'title': 'Buổi 5',
            'start_time': '2026-11-09T12:00:00Z',
            'end_time': '2026-11-09T13:30:00Z',
            'status': 'in_progress',
            'attendance_status': null,
          },
          {
            'id': 's4',
            'title': 'Buổi 4',
            'start_time': '2026-11-07T12:00:00Z',
            'end_time': '2026-11-07T13:30:00Z',
            'status': 'cancelled',
            'attendance_status': null,
          },
        ],
        'grades': [
          {'title': 'Bài 1', 'score': 8, 'max_score': 10},
          {'title': 'Giữa kỳ', 'score': 45, 'max_score': 50},
        ],
        'attendance': {
          'total_sessions': 2,
          'present': 1,
          'absent': 1,
          'late': 0,
          'excused': 0,
        },
      };

      test('should map teacher, sessions, attendance and grades', () async {
        reply = (_) => ok(classJson());

        final detail = (await repo().getClassDetail('cls-1', childId: _child))!;

        expect(adapter.requests.single.path, '$_base/classes/cls-1');
        expect(detail.teacherName, 'Nguyễn Thị Hoa');
        expect(detail.teacherInitials, 'NH');
        expect(detail.instructorId, 'gv-1');
        expect(detail.lessons, hasLength(5));
        expect(detail.lessons[0].attendance, ClassAttendanceStatus.present);
        expect(detail.lessons[1].attendance, ClassAttendanceStatus.absent);
        expect(detail.lessons[2].status, ClassLessonStatus.upcoming);
        // Buổi đang học không bị hiển thị thành sắp học
        expect(detail.lessons[3].status, ClassLessonStatus.inProgress);
        expect(detail.lessons[4].status, ClassLessonStatus.cancelled);
        // Buổi hủy không tính vào tổng
        expect(detail.completedSessions, 2);
        expect(detail.totalSessions, 4);
        // (present + late) / total_sessions = 1/2
        expect(detail.attendanceRatePercent, 50);
        // (8/10 + 45/50) / 2 trên thang 10 = 8.5
        expect(detail.averageGrade, closeTo(8.5, 1e-9));
        expect(detail.isPreview, isFalse);
      });

      test('should keep null metrics when no attendance or grades', () async {
        reply = (_) => ok(
          classJson()
            ..['grades'] = const <Object>[]
            ..['attendance'] = {'total_sessions': 0},
        );

        final detail = (await repo().getClassDetail('cls-1', childId: _child))!;

        expect(detail.attendanceRatePercent, isNull);
        expect(detail.averageGrade, isNull);
      });

      test('should return null on 404 and rethrow 403', () async {
        reply = (_) => error(404, 'ERR_NOT_FOUND');
        expect(await repo().getClassDetail('cls-x', childId: _child), isNull);

        reply = (_) => error(403, 'ERR_CHILD_NOT_LINKED');
        await expectLater(
          repo().getClassDetail('cls-1', childId: _child),
          throwsA(isA<DioException>()),
        );
      });

      test('should use sample without API for demo child in preview', () async {
        final detail = await repo(preview: true).getClassDetail(
          'x',
          childId: ParentLearningRepositoryImpl.studentMinhId,
        );

        expect(detail!.isPreview, isTrue);
        expect(adapter.requests, isEmpty);
      });
    });

    group('GET /insights', () {
      Map<String, dynamic> insightsJson() => {
        'period': 'month',
        'range': {'from': '2026-11-01T17:00:00Z', 'to': '2026-11-29T17:00:00Z'},
        'previous_range': {
          'from': '2026-10-04T17:00:00Z',
          'to': '2026-11-01T17:00:00Z',
        },
        'metrics': {
          'average_score': {
            'value': 72.5,
            'previous': 85,
            'trend': 'down',
            'formula': 'f1',
          },
          'submitted_count': {'value': 3, 'formula': 'f2'},
          'overdue_count': {'value': 2, 'formula': 'f3'},
          'attendance_rate': {
            'value': null,
            'previous': null,
            'trend': 'flat',
            'formula': 'f4',
          },
        },
        'series': [
          {
            'bucket_start': '2026-11-01T17:00:00Z',
            'average_score': 70,
            'submitted_count': 1,
          },
          {
            'bucket_start': '2026-11-08T17:00:00Z',
            'average_score': null,
            'submitted_count': 0,
          },
        ],
        'notes': ['Có 2 bài tập đã quá hạn mà con chưa nộp.'],
      };

      test('should pass period and map metrics', () async {
        reply = (_) => ok(insightsJson());

        final data = await repo().getChildInsights(_child, period: 'month');

        final req = adapter.requests.single;
        expect(req.path, '$_base/insights');
        expect(req.queryParameters, {'period': 'month'});
        expect(data.averageScore.value, 72.5);
        expect(data.averageScore.trend, ParentInsightTrend.down);
        expect(data.attendanceRate.value, isNull);
        expect(data.submittedCount, 3);
        expect(data.overdueCount, 2);
        expect(data.series, hasLength(2));
        expect(data.series[1].averageScore, isNull);
        expect(data.notes, ['Có 2 bài tập đã quá hạn mà con chưa nộp.']);
        expect(data.hasData, isTrue);
      });

      test('should rethrow 403 instead of empty insights', () async {
        reply = (_) => error(403, 'ERR_CHILD_PERMISSION_DENIED');

        await expectLater(
          repo(preview: true).getChildInsights(_child),
          throwsA(isA<DioException>()),
        );
      });
    });

    group('GET /recommended-courses', () {
      test('should map course DTO with active discount', () async {
        reply = (_) => ok({
          'items': [
            _course('c1', price: '450000', discount: '300000'),
            _course('c2', price: 200000),
          ],
        });

        final items = await repo(preview: true).getRecommendedCourses(_child);

        expect(adapter.requests.single.path, '$_base/recommended-courses');
        expect(items.map((c) => c.id), ['c1', 'c2']);
        expect(items[0].tuitionFee, 300000);
        expect(items[0].originalFee, 450000);
        expect(items[1].tuitionFee, 200000);
        expect(items[1].originalFee, isNull);
        expect(items[0].reasonDescription, contains('Lập trình'));
        expect(items[0].teacherName, 'Thầy c1');
        expect(items[0].tagLabel, 'Lập trình');
        expect(items[0].totalLessons, 12);
        // Backend không chấm % phù hợp
        expect(items[0].matchPercent, isNull);
        expect(items.every((c) => !c.isPreview), isTrue);
      });

      test(
        'should build detail from fetched list without extra call',
        () async {
          reply = (_) => ok({
            'items': [_course('c1')],
          });
          final r = repo();
          await r.getRecommendedCourses(_child);

          final detail = (await r.getRecommendedCourseDetail(
            'c1',
            childId: _child,
          ))!;

          expect(adapter.requests, hasLength(1));
          expect(detail.courseName, 'Khóa c1');
          expect(detail.rating, 4.5);
          expect(detail.reviewCount, 8);
          expect(detail.studentCount, 40);
          expect(detail.level, 'beginner');
          expect(detail.objectives, ['Hiểu vòng lặp']);
          // Field mẫu không có trong DTO => null, không dùng default demo
          expect(detail.guaranteeNote, isNull);
          expect(detail.scheduleFixed, isNull);
          expect(detail.syllabusModules, isEmpty);
        },
      );

      test('should return empty list for empty API response', () async {
        reply = (_) => ok({'items': const <Object>[]});

        expect(await repo().getRecommendedCourses(_child), isEmpty);
      });

      test('should rethrow network error', () async {
        reply = (_) => error(500, 'ERR_INTERNAL');

        await expectLater(
          repo().getRecommendedCourses(_child),
          throwsA(isA<DioException>()),
        );
      });
    });
  });

  group('ParentHomeRepositoryImpl', () {
    test('getAlerts should request status=overdue and page by total', () async {
      final adapter = FakeParentAdapter((o) {
        final page = o.queryParameters['page'] as int;
        return ok({
          'assignments': [
            for (var i = 0; i < (page == 1 ? 50 : 1); i++)
              {
                'id': 'asg-$page-$i',
                'title': 'Bài $i',
                'status': 'overdue',
                'due_date': '2026-11-01T00:00:00Z',
              },
          ],
          'total': 51,
          'page': page,
          'page_size': 50,
        });
      });
      final repo = ParentHomeRepositoryImpl(
        apiClient: fakeParentApi(adapter),
        enablePreviewFallback: false,
      );

      final alerts = await repo.getAlerts(childId: _child);

      expect(adapter.requests, hasLength(2));
      for (final r in adapter.requests) {
        expect(r.path, '$_base/assignments');
        expect(r.queryParameters['status'], 'overdue');
      }
      expect(alerts, hasLength(51));
      expect(alerts.every((a) => a.partialNotice == null), isTrue);
    });

    test('getAlerts should rethrow for real child even in preview', () async {
      final adapter = FakeParentAdapter((_) => error(500, 'ERR_INTERNAL'));
      final repo = ParentHomeRepositoryImpl(
        apiClient: fakeParentApi(adapter),
        enablePreviewFallback: true,
      );

      await expectLater(
        repo.getAlerts(childId: _child),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('FamilyInsightsRepositoryImpl', () {
    FakeReply insightsFor(String id, {int overdue = 0, String trend = 'up'}) =>
        ok({
          'period': 'week',
          'range': {
            'from': '2026-11-22T17:00:00Z',
            'to': '2026-11-29T17:00:00Z',
          },
          'metrics': {
            'average_score': {'value': 80, 'previous': 70, 'trend': trend},
            'submitted_count': {'value': 2},
            'overdue_count': {'value': overdue},
            'attendance_rate': {'value': 100, 'previous': 100, 'trend': 'flat'},
          },
          'series': const <Object>[],
          'notes': [if (overdue > 0) 'Có $overdue bài tập đã quá hạn.'],
        });

    test('getInsights should build one real card per child', () async {
      final adapter = FakeParentAdapter((o) {
        if (o.path == '/api/me/children') {
          return ok([
            {'id': 'a', 'username': 'a', 'full_name': 'An'},
            {'id': 'b', 'username': 'b', 'full_name': 'Bình'},
            {'id': 'c', 'username': 'c', 'full_name': 'Chi'},
          ]);
        }
        return switch (o.path) {
          '/api/parent/children/a/insights' => insightsFor('a', overdue: 2),
          '/api/parent/children/b/insights' => insightsFor('b'),
          // Phụ huynh tắt quyền xem con c => bỏ qua, không báo lỗi cả hộp thư
          _ => error(403, 'ERR_CHILD_PERMISSION_DENIED'),
        };
      });
      final repo = FamilyInsightsRepositoryImpl(
        apiClient: fakeParentApi(adapter),
        enablePreviewFallback: true,
      );

      final items = (await repo.getInsights()).valueOrNull!;

      expect(items.map((i) => i.childId), ['a', 'b']);
      expect(items.every((i) => !i.isPreview), isTrue);
      expect(items[0].category, FamilyInsightCategory.attention);
      expect(items[0].description, 'Có 2 bài tập đã quá hạn.');
      expect(items[1].category, FamilyInsightCategory.breakthrough);
      expect(items[1].metrics.first.kind, InsightMetricKind.averageScore);
      expect(items[1].metrics.first.value, '80%');
      expect(items[1].metrics.first.delta, '+10');
      expect(
        adapter.requests
            .where((r) => r.path.endsWith('/insights'))
            .every((r) => r.queryParameters['period'] == 'week'),
        isTrue,
      );
    });

    test(
      'getInsights should return failure on server error for real child',
      () async {
        final adapter = FakeParentAdapter((o) {
          if (o.path == '/api/me/children') {
            return ok([
              {'id': 'a', 'username': 'a', 'full_name': 'An'},
            ]);
          }
          return error(500, 'ERR_INTERNAL');
        });
        final repo = FamilyInsightsRepositoryImpl(
          apiClient: fakeParentApi(adapter),
          enablePreviewFallback: true,
        );

        expect((await repo.getInsights()).errorOrNull, isA<ServerFailure>());
      },
    );

    for (final childId in [null, 'a']) {
      test('getInsights should fail on children list error in preview '
          '(childId=$childId)', () async {
        final adapter = FakeParentAdapter((_) => error(500, 'ERR_INTERNAL'));
        final repo = FamilyInsightsRepositoryImpl(
          apiClient: fakeParentApi(adapter),
          enablePreviewFallback: true,
        );

        // Lỗi list con không được che thành sample hay rỗng
        expect(
          (await repo.getInsights(childId: childId)).errorOrNull,
          isA<ServerFailure>(),
        );
      });
    }

    test('getInsights should use samples only when no real child', () async {
      final adapter = FakeParentAdapter((_) => ok(const <Object>[]));
      final repo = FamilyInsightsRepositoryImpl(
        apiClient: fakeParentApi(adapter),
        enablePreviewFallback: true,
      );

      final items = (await repo.getInsights()).valueOrNull!;

      expect(items, isNotEmpty);
      expect(items.every((i) => i.isPreview), isTrue);
    });
  });
}
