import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';

class _Api extends Mock implements ParentHomeApiClient {}

HttpResponse<dynamic> _ok(Object body) => HttpResponse<dynamic>(
  body,
  Response<dynamic>(requestOptions: RequestOptions(), data: body),
);

const _childId = 'child-real-1';

Map<String, dynamic> _course(String id, num progress, {String? completed}) => {
  'id': 'enr-$id',
  'course_id': id,
  'course_name': 'Khóa $id',
  'instructor_name': 'GV $id',
  'progress_percent': progress,
  'completed_at': ?completed,
  'enrolled_at': '2026-11-01T00:00:00Z',
};

void main() {
  group('ParentLearningRepositoryImpl', () {
    late _Api api;

    DioException notFound() => DioException(
      requestOptions: RequestOptions(),
      response: Response<dynamic>(
        requestOptions: RequestOptions(),
        statusCode: 404,
      ),
    );

    setUp(() {
      api = _Api();
      // Default: con chưa có lớp / gợi ý; test cần thì override
      when(
        () => api.getClasses(
          any(),
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer(
        (_) async => _ok({
          'data': {'items': const <Object>[], 'total': 0, 'page_size': 50},
        }),
      );
      when(
        () => api.getRecommendedCourses(any(), limit: any(named: 'limit')),
      ).thenAnswer(
        (_) async => _ok({
          'data': {'items': const <Object>[]},
        }),
      );
      when(() => api.getClassDetail(any(), any())).thenThrow(notFound());
    });

    ParentLearningRepositoryImpl repo({bool preview = false}) =>
        ParentLearningRepositoryImpl(
          apiClient: api,
          enablePreviewFallback: preview,
        );

    void stubCoursesPage(
      int page,
      List<Map<String, dynamic>> courses, {
      required int total,
      int pageSize = 50,
    }) {
      when(
        () => api.getCourses(
          _childId,
          page: page,
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer(
        (_) async => _ok({
          'data': {
            'courses': courses,
            'total': total,
            'page': page,
            'page_size': pageSize,
          },
        }),
      );
    }

    void stubAssignmentStats(String childId, Map<String, int> stats) {
      when(
        () => api.getAssignments(
          childId,
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer(
        (_) async => _ok({
          'data': {
            'assignments': const <Map<String, dynamic>>[],
            'stats': stats,
            'total': 0,
            'page': 1,
            'page_size': 1,
          },
        }),
      );
    }

    // Sinh trang theo page; trang cuối có thể thiếu, total do server báo
    void stubCoursePages({required int total, int? fullPagesForever}) {
      when(
        () => api.getCourses(
          _childId,
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer((inv) async {
        final page = inv.namedArguments[#page] as int;
        final start = (page - 1) * 50;
        final count = fullPagesForever != null
            ? 50
            : (total - start).clamp(0, 50);
        return _ok({
          'data': {
            'courses': [
              for (var i = start; i < start + count; i++)
                _course(
                  'k$i',
                  i == total - 1 ? 100 : 0,
                  completed: i == total - 1 ? '2026-11-02T00:00:00Z' : null,
                ),
            ],
            'total': total,
            'page': page,
            'page_size': 50,
          },
        });
      });
    }

    void stubChildren(List<String> ids) {
      when(
        () => api.getChildren(
          page: any(named: 'page'),
          pageSize: any(named: 'pageSize'),
        ),
      ).thenAnswer(
        (_) async => _ok({
          'data': [
            for (final id in ids)
              {'id': id, 'username': 'u-$id', 'full_name': 'Con $id'},
          ],
        }),
      );
    }

    group('getProgressOverview', () {
      test(
        'should derive counts from courses total and completed_at',
        () async {
          stubCoursesPage(1, [
            _course('a', 100, completed: '2026-11-20T00:00:00Z'),
            _course('b', 40),
            _course('c', 10),
          ], total: 3);

          final data = (await repo().getProgressOverview(_childId))!;

          expect(data.isPreview, isFalse);
          expect(data.overview.activeCourseCount, 3);
          expect(data.overview.completedCourseCount, 1);
          expect(data.overview.studyingCourseCount, 2);
          // (100 + 40 + 10) / 3 = 50%, khác completion rate 33%
          expect(data.overview.averageProgressPercent, closeTo(0.5, 1e-9));
          expect(data.overview.courseCompletionRate, closeTo(1 / 3, 1e-9));
          expect(data.courses.map((c) => c.courseId), ['a', 'b', 'c']);
          expect(data.courses[1].progressPercent, closeTo(0.4, 1e-9));
          expect(data.courses[1].teacherName, 'GV b');
          expect(data.courses[0].isCompleted, isTrue);
          expect(data.courses[1].isCompleted, isFalse);
          // Không bịa số buổi khi API không trả
          expect(data.courses[1].totalSessions, isNull);
          expect(data.courses[0].certificateText, isNull);
          expect(data.homeroomNote, isNull);
        },
      );

      test('should not call overview endpoint', () async {
        stubCoursesPage(1, [_course('a', 20)], total: 1);

        await repo().getProgressOverview(_childId);

        verifyNever(() => api.getOverview(any()));
      });

      test('should not count 100% course without completed_at', () async {
        stubCoursesPage(1, [_course('a', 100)], total: 1);

        final data = (await repo().getProgressOverview(_childId))!;

        expect(data.overview.completedCourseCount, 0);
        expect(data.overview.studyingCourseCount, 1);
        expect(data.courses.single.isCompleted, isFalse);
      });

      test('should use total from courses response as course count', () async {
        stubCoursesPage(
          1,
          [_course('a', 20), _course('b', 40)],
          total: 3,
          pageSize: 2,
        );
        stubCoursesPage(
          2,
          [_course('c', 60, completed: '2026-11-20T00:00:00Z')],
          total: 3,
          pageSize: 2,
        );

        final data = (await repo().getProgressOverview(_childId))!;

        expect(data.courses.length, 3);
        expect(data.totalCourseCount, 3);
        expect(data.overview.activeCourseCount, 3);
        expect(data.overview.completedCourseCount, 1);
        expect(data.overview.averageProgressPercent, closeTo(0.4, 1e-9));
        verify(
          () => api.getCourses(
            _childId,
            page: 2,
            pageSize: any(named: 'pageSize'),
          ),
        ).called(1);
      });

      test('should keep loading pages past 1000 courses by total', () async {
        stubCoursePages(total: 1001);

        final data = (await repo().getProgressOverview(_childId))!;

        expect(data.courses, hasLength(1001));
        expect(data.courses.last.courseId, 'k1000');
        expect(data.overview.completedCourseCount, 1);
        // Mô tả do UI dựng theo locale; repository giữ số liệu thô
        expect(data.overview.progressStatusText, isNull);
        expect(data.overview.isPartial, isFalse);
        expect(data.overview.loadedCourseCount, 1001);
      });

      test('should label partial scope when pages stop before total', () async {
        // Server báo total lớn nhưng cap an toàn chặn loop
        stubCoursePages(total: 20000, fullPagesForever: 50);

        final data = (await repo().getProgressOverview(_childId))!;

        expect(data.courses.length, lessThan(20000));
        expect(data.totalCourseCount, 20000);
        expect(data.overview.progressStatusText, isNull);
        expect(data.overview.isPartial, isTrue);
        expect(data.overview.loadedCourseCount, data.courses.length);
      });

      test(
        'should mark counts as partial scope when pages stop before total',
        () async {
          stubCoursePages(total: 20000, fullPagesForever: 50);

          final overview = (await repo().getProgressOverview(
            _childId,
          ))!.overview;

          expect(overview.activeCourseCount, 20000);
          expect(overview.loadedCourseCount, 10000);
          expect(overview.isPartial, isTrue);
          expect(
            overview.studyingCourseCount + overview.completedCourseCount,
            10000,
          );
        },
      );

      test('should not mark counts partial when all pages loaded', () async {
        stubCoursePages(total: 1001);

        final overview = (await repo().getProgressOverview(_childId))!.overview;

        expect(overview.isPartial, isFalse);
      });

      test('should keep 0% progress as valid value', () async {
        stubCoursesPage(1, [_course('a', 0)], total: 1);

        final data = (await repo().getProgressOverview(_childId))!;

        expect(data.overview.averageProgressPercent, 0.0);
        expect(data.overview.courseCompletionRate, 0.0);
      });

      test('should return null average when child has no course', () async {
        stubCoursesPage(1, const [], total: 0);

        final data = (await repo().getProgressOverview(_childId))!;

        expect(data.courses, isEmpty);
        expect(data.overview.activeCourseCount, 0);
        expect(data.overview.averageProgressPercent, isNull);
        expect(data.overview.courseCompletionRate, isNull);
      });

      test('should rethrow courses error instead of empty list', () {
        when(
          () => api.getCourses(
            _childId,
            page: any(named: 'page'),
            pageSize: any(named: 'pageSize'),
          ),
        ).thenThrow(DioException(requestOptions: RequestOptions()));

        expect(
          repo().getProgressOverview(_childId),
          throwsA(isA<DioException>()),
        );
      });

      test(
        'should not return demo for mock id when preview disabled',
        () async {
          when(
            () => api.getCourses(
              any(),
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            ),
          ).thenThrow(DioException(requestOptions: RequestOptions()));

          expect(
            repo().getProgressOverview(
              ParentLearningRepositoryImpl.studentMinhId,
            ),
            throwsA(isA<DioException>()),
          );
        },
      );

      test('should mark mock data as preview', () async {
        final data = await repo(
          preview: true,
        ).getProgressOverview(ParentLearningRepositoryImpl.studentMinhId);

        expect(data!.isPreview, isTrue);
      });
    });

    group('getAllLearningHubData', () {
      test('should only return real children without sample merge', () async {
        stubChildren([_childId]);
        stubCoursesPage(1, [_course('a', 30), _course('b', 70)], total: 2);
        stubAssignmentStats(_childId, {
          'in_progress': 2,
          'not_started': 1,
          'overdue': 4,
        });
        when(
          () => api.getClasses(
            _childId,
            page: any(named: 'page'),
            pageSize: any(named: 'pageSize'),
          ),
        ).thenAnswer(
          (_) async => _ok({
            'data': {
              'items': [
                {'id': 'cls-1', 'name': 'Lớp A', 'instructor_id': 'gv-1'},
              ],
              'total': 1,
              'page_size': 50,
            },
          }),
        );

        final hubs = await repo(preview: true).getAllLearningHubData();

        expect(hubs.keys, [_childId]);
        final hub = hubs[_childId]!;
        // Số lớp từ /classes, không phải 2 khóa của /courses
        expect(hub.activeClassCount, 1);
        expect(hub.activeClassNames, ['Lớp A']);
        expect(hub.classes.single.instructorId, 'gv-1');
        // Chưa nộp = not_started + overdue; in_progress tách sang chờ chấm
        expect(hub.pendingHomeworkCount, 5);
        expect(hub.overdueHomeworkCount, 4);
        expect(hub.awaitingReviewHomeworkCount, 2);
        expect(hub.courses.map((c) => c.progress), [0.3, 0.7]);
        // TB progress_percent (30+70)/2, không phải completed/enrolled
        expect(hub.courseProgressPercent, closeTo(0.5, 1e-9));
        verifyNever(() => api.getOverview(any()));
      });

      test('should average every course past 1000 for hub', () async {
        stubChildren([_childId]);
        stubCoursePages(total: 1001);
        stubAssignmentStats(_childId, const {});

        final hub = (await repo().getAllLearningHubData())[_childId]!;

        // Chỉ khóa cuối 100%: TB = 1/1001, không phải 0 của 1000 khóa đầu
        expect(hub.courseProgressPercent, closeTo(1 / 1001, 1e-9));
      });

      test(
        'should hide hub average when courses are not fully loaded',
        () async {
          stubChildren([_childId]);
          stubCoursePages(total: 20000, fullPagesForever: 50);
          stubAssignmentStats(_childId, const {});

          final hub = (await repo().getAllLearningHubData())[_childId]!;

          expect(hub.courseProgressPercent, isNull);
        },
      );

      test('should keep null progress when child has no course', () async {
        stubChildren([_childId]);
        stubCoursesPage(1, const [], total: 0);
        stubAssignmentStats(_childId, const {});

        final hub = (await repo().getAllLearningHubData())[_childId]!;

        expect(hub.activeClassCount, 0);
        expect(hub.courseProgressPercent, isNull);
      });

      test('should rethrow courses error instead of zero hub', () {
        stubChildren([_childId]);
        when(
          () => api.getCourses(
            _childId,
            page: any(named: 'page'),
            pageSize: any(named: 'pageSize'),
          ),
        ).thenThrow(DioException(requestOptions: RequestOptions()));
        stubAssignmentStats(_childId, const {});

        expect(repo().getAllLearningHubData(), throwsA(isA<DioException>()));
      });

      test('should rethrow assignments error instead of zero hub', () {
        stubChildren([_childId]);
        stubCoursesPage(1, const [], total: 0);
        when(
          () => api.getAssignments(
            _childId,
            page: any(named: 'page'),
            pageSize: any(named: 'pageSize'),
          ),
        ).thenThrow(DioException(requestOptions: RequestOptions()));

        expect(repo().getAllLearningHubData(), throwsA(isA<DioException>()));
      });

      test(
        'should fetch real data for mock id when preview disabled',
        () async {
          const minh = ParentLearningRepositoryImpl.studentMinhId;
          stubChildren([minh]);
          when(
            () => api.getCourses(
              minh,
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            ),
          ).thenAnswer(
            (_) async => _ok({
              'data': {
                'courses': const <Map<String, dynamic>>[],
                'total': 0,
                'page': 1,
                'page_size': 50,
              },
            }),
          );
          stubAssignmentStats(minh, const {});

          final hub = (await repo().getAllLearningHubData())[minh]!;

          // Không dùng sample 68% của Minh
          expect(hub.courseProgressPercent, isNull);
          expect(hub.activeClassCount, 0);
        },
      );

      test(
        'should use sample hub for mock child when preview enabled',
        () async {
          stubChildren(const []);
          // Tùng (con demo fallback) gọi API thật bị 403
          when(
            () => api.getCourses(
              any(),
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            ),
          ).thenThrow(DioException(requestOptions: RequestOptions()));
          stubAssignmentStats(
            ParentLearningRepositoryImpl.studentTungId,
            const {},
          );

          final hubs = await repo(preview: true).getAllLearningHubData();

          final minh = hubs[ParentLearningRepositoryImpl.studentMinhId]!;
          expect(minh.courseProgressPercent, 0.68);
          final tung = hubs[ParentLearningRepositoryImpl.studentTungId]!;
          expect(tung.courseProgressPercent, isNull);
          verifyNever(
            () => api.getCourses(
              ParentLearningRepositoryImpl.studentMinhId,
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            ),
          );
        },
      );
    });

    group('getRecommendedCourseDetail', () {
      const minh = ParentLearningRepositoryImpl.studentMinhId;

      test('should return null when course is not recommended', () async {
        final detail = await repo(
          preview: true,
        ).getRecommendedCourseDetail('c1', childId: _childId);
        expect(detail, isNull);
      });

      test('should return null for mock child when preview disabled', () async {
        final detail = await repo().getRecommendedCourseDetail(
          'c1',
          childId: minh,
        );
        expect(detail, isNull);
      });

      test('should mark demo detail for mock child in preview', () async {
        final detail = await repo(
          preview: true,
        ).getRecommendedCourseDetail('c1', childId: minh);
        expect(detail!.isPreview, isTrue);
      });
    });

    group('preview vs real sources', () {
      const minh = ParentLearningRepositoryImpl.studentMinhId;

      test('getLearningInsights should return null for real child', () async {
        expect(await repo(preview: true).getLearningInsights(_childId), isNull);
      });

      test(
        'getLearningInsights should not leak demo when preview disabled',
        () async {
          expect(await repo().getLearningInsights(minh), isNull);
        },
      );

      test(
        'getLearningInsights should mark demo when preview enabled',
        () async {
          final data = await repo(preview: true).getLearningInsights(minh);
          expect(data!.isPreview, isTrue);
        },
      );

      test('getRecommendedCourses should be empty when API is empty', () async {
        expect(await repo().getRecommendedCourses(minh), isEmpty);
        expect(
          await repo(preview: true).getRecommendedCourses(_childId),
          isEmpty,
        );
      });

      test('getRecommendedCourses should mark demo items', () async {
        final items = await repo(preview: true).getRecommendedCourses(minh);
        expect(items, isNotEmpty);
        expect(items.every((c) => c.isPreview), isTrue);
      });

      test(
        'getClassDetail should return null on 404 or missing child',
        () async {
          expect(await repo().getClassDetail('x', childId: minh), isNull);
          expect(await repo(preview: true).getClassDetail('x'), isNull);
          expect(
            await repo(preview: true).getClassDetail('x', childId: _childId),
            isNull,
          );
        },
      );

      test('getClassDetail should mark demo when preview enabled', () async {
        final data = await repo(
          preview: true,
        ).getClassDetail('x', childId: minh);
        expect(data!.isPreview, isTrue);
      });
    });
  });
}
