import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/features/parent/data/models/parent_alert_item.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/parent_home_repository_impl.dart';

class _Api extends Mock implements ParentHomeApiClient {}

HttpResponse<dynamic> _ok(Object body) => HttpResponse<dynamic>(
  body,
  Response<dynamic>(requestOptions: RequestOptions(), data: body),
);

const _childId = 'child-real-1';

void main() {
  group('ParentHomeRepositoryImpl', () {
    late _Api api;

    setUp(() {
      api = _Api();
      when(() => api.getChildren()).thenAnswer(
        (_) async => _ok({
          'data': [
            {'id': _childId, 'email': 'an@example.com', 'full_name': 'An'},
          ],
        }),
      );
    });

    ParentHomeRepositoryImpl repo({bool preview = false}) =>
        ParentHomeRepositoryImpl(
          apiClient: api,
          enablePreviewFallback: preview,
        );

    void stubGrades(Object data) {
      when(
        () => api.getGrades(_childId),
      ).thenAnswer((_) async => _ok({'data': data}));
    }

    test('getAnalytics should average final_grades from response', () async {
      stubGrades({
        'grades': [
          {'score': 100, 'max_score': 100},
        ],
        'final_grades': [
          {'class_name': 'Toán 6', 'weighted_average': 8.0},
          {'class_name': 'Văn 6', 'weighted_average': 7.0},
        ],
      });

      final result = await repo().getAnalytics(childId: _childId);

      expect(result, isNotNull);
      expect(result!.averageScore, 7.5);
      expect(result.gradedClassCount, 2);
      // Nhãn do UI dựng theo locale từ gradedClassCount
      expect(result.reportLabel, isNull);
      expect(result.gradedClassCount, 2);
      // Nhiều lớp => không tự gán tên một môn
      expect(result.subjectName, isNull);
    });

    test(
      'getAnalytics should not attach hard-coded trend or insight',
      () async {
        stubGrades({
          'final_grades': [
            {'class_name': 'Toán 6', 'weighted_average': 9.0},
          ],
        });

        final result = (await repo().getAnalytics(childId: _childId))!;

        expect(result.subjectName, 'Toán 6');
        expect(result.progressPercent, isNull);
        expect(result.insightText, isNull);
        expect(result.weeklyTrend, isEmpty);
        expect(result.isPreview, isFalse);
        expect(result.reportLabel, isNot(contains('tuần')));
      },
    );

    test('getAnalytics should keep 0.0 average as valid value', () async {
      stubGrades({
        'final_grades': [
          {'class_name': 'Toán 6', 'weighted_average': 0},
        ],
      });

      final result = await repo().getAnalytics(childId: _childId);

      expect(result, isNotNull);
      expect(result!.averageScore, 0.0);
    });

    test('getAnalytics should read class grades with scale from grades '
        'when final_grades is empty', () async {
      // Shape hiện tại của backend: final_grades luôn rỗng
      stubGrades({
        'grades': [
          {
            'class_id': 'k1',
            'class_name': 'Toán 6',
            'score': 9,
            'max_score': 10,
          },
          {
            'class_id': 'k1',
            'class_name': 'Toán 6',
            'score': 8,
            'max_score': 10,
          },
          {
            'class_id': 'k2',
            'class_name': 'Văn 6',
            'score': 40,
            'max_score': 50,
          },
        ],
        'final_grades': <dynamic>[],
      });

      final result = await repo().getAnalytics(childId: _childId);

      expect(result, isNotNull);
      // Không có điểm tổng kết => null, không dựng số
      expect(result!.averageScore, isNull);
      expect(result.gradedClassCount, isNull);
      expect(result.reportLabel, isNull);
      expect(result.gradedClassCount, isNull);
      expect(result.classGrades, hasLength(2));
      expect(
        result.classGrades.map((g) => (g.className, g.score, g.maxScore)),
        [('Toán 6', 8.5, 10.0), ('Văn 6', 40.0, 50.0)],
      );
      expect(result.classGrades.first.gradeCount, 2);
    });

    test('getAnalytics should fall back to class average when final_grades '
        'is empty and classes share one scale', () async {
      stubGrades({
        'grades': [
          {'class_id': 'k1', 'class_name': 'A', 'score': 9.4, 'max_score': 10},
          {'class_id': 'k2', 'class_name': 'B', 'score': 9, 'max_score': 10},
        ],
        'final_grades': <dynamic>[],
      });

      final result = await repo().getAnalytics(childId: _childId);

      expect(result!.averageScore, 9.2);
      expect(result.gradedClassCount, 2);
    });

    test(
      'getAnalytics should convert mixed scales of a class to percent',
      () async {
        stubGrades({
          'grades': [
            {
              'class_id': 'k1',
              'class_name': 'Toán 6',
              'score': 9,
              'max_score': 10,
            },
            {
              'class_id': 'k1',
              'class_name': 'Toán 6',
              'score': 70,
              'max_score': 100,
            },
          ],
          'final_grades': <dynamic>[],
        });

        final grade = (await repo().getAnalytics(
          childId: _childId,
        ))!.classGrades.single;

        expect(grade.score, 80.0);
        expect(grade.maxScore, 100.0);
      },
    );

    test('getAnalytics should return null when no grade at all', () async {
      stubGrades({'grades': <dynamic>[], 'final_grades': <dynamic>[]});

      expect(await repo().getAnalytics(childId: _childId), isNull);
    });

    test('getAnalytics should rethrow API error instead of empty', () {
      when(
        () => api.getGrades(_childId),
      ).thenThrow(DioException(requestOptions: RequestOptions()));

      expect(
        repo().getAnalytics(childId: _childId),
        throwsA(isA<DioException>()),
      );
    });

    test(
      'getAnalyticsList should return empty when no children linked',
      () async {
        when(
          () => api.getChildren(),
        ).thenAnswer((_) async => _ok({'data': <dynamic>[]}));

        expect(await repo().getAnalyticsList(), isEmpty);
        verifyNever(() => api.getGrades(any()));
      },
    );

    test('getAnalyticsList should not replace real empty data with demo '
        'when preview enabled', () async {
      stubGrades({'final_grades': <dynamic>[]});

      final list = await repo(
        preview: true,
      ).getAnalyticsList(childId: _childId);

      expect(list, isEmpty);
    });

    test('getAnalyticsList should rethrow real child API error '
        'instead of demo report when preview enabled', () async {
      when(() => api.getGrades(_childId)).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          response: Response<dynamic>(
            requestOptions: RequestOptions(),
            statusCode: 403,
          ),
        ),
      );

      await expectLater(
        repo(preview: true).getAnalyticsList(childId: _childId),
        throwsA(isA<DioException>()),
      );
    });

    test('getAnalytics should rethrow real child API error '
        'when preview enabled', () async {
      when(
        () => api.getGrades(_childId),
      ).thenThrow(DioException(requestOptions: RequestOptions()));

      await expectLater(
        repo(preview: true).getAnalytics(childId: _childId),
        throwsA(isA<DioException>()),
      );
    });

    test('getAnalyticsList all children should rethrow real child error '
        'when preview enabled', () async {
      when(
        () => api.getGrades(_childId),
      ).thenThrow(DioException(requestOptions: RequestOptions()));

      await expectLater(
        repo(preview: true).getAnalyticsList(),
        throwsA(isA<DioException>()),
      );
    });

    group('preview demo list (no linked child)', () {
      const tungId = ParentHomeRepositoryImpl.studentTungId;

      setUp(() {
        when(
          () => api.getChildren(),
        ).thenAnswer((_) async => _ok({'data': <dynamic>[]}));
      });

      test('getAnalyticsList should flag demo per report, '
          'not on real-ID report', () async {
        when(() => api.getGrades(tungId)).thenAnswer(
          (_) async => _ok({
            'data': {
              'grades': [
                {
                  'class_id': 'k1',
                  'class_name': 'Toán 12',
                  'score': 9,
                  'max_score': 10,
                },
              ],
              'final_grades': <dynamic>[],
            },
          }),
        );

        final list = await repo(preview: true).getAnalyticsList();

        final tung = list.singleWhere((a) => a.childId == tungId);
        expect(tung.isPreview, isFalse);
        // Điểm thật từ grades của lớp, không phải số mẫu
        expect(tung.averageScore, 9.0);
        final demo = list.where((a) => a.childId != tungId).toList();
        expect(demo, hasLength(2));
        expect(demo.every((a) => a.isPreview), isTrue);
      });

      test('getAnalyticsList should not attach sample score to real-ID '
          'child when its API fails', () async {
        when(
          () => api.getGrades(tungId),
        ).thenThrow(DioException(requestOptions: RequestOptions()));

        final list = await repo(preview: true).getAnalyticsList();

        expect(list.where((a) => a.childId == tungId), isEmpty);
        expect(list.every((a) => a.isPreview), isTrue);
      });
    });

    test(
      'getAlerts should tag overdue alerts with the fetched child',
      () async {
        // BE /assignments không trả student_id => UI cần childId để tra tên
        when(
          () => api.getAssignments(
            _childId,
            page: 1,
            pageSize: 50,
            status: 'overdue',
          ),
        ).thenAnswer(
          (_) async => _ok({
            'data': {
              'assignments': [
                {'id': 'late', 'title': 'Bài trễ', 'status': 'overdue'},
              ],
              'total': 1,
            },
          }),
        );

        final alerts = await repo().getAlerts(childId: _childId);

        expect(alerts.single.childId, _childId);
      },
    );

    test(
      'getAlerts should include overdue assignments from later pages',
      () async {
        // Trang 1 đủ 50 bài chưa quá hạn, bài overdue nằm ở trang 2
        final page1 = List.generate(
          50,
          (i) => {'id': 'a$i', 'title': 'Bài $i', 'status': 'not_started'},
        );
        when(
          () => api.getAssignments(
            _childId,
            page: 1,
            pageSize: 50,
            status: 'overdue',
          ),
        ).thenAnswer(
          (_) async => _ok({
            'data': {'assignments': page1, 'total': 51, 'page_size': 50},
          }),
        );
        when(
          () => api.getAssignments(
            _childId,
            page: 2,
            pageSize: 50,
            status: 'overdue',
          ),
        ).thenAnswer(
          (_) async => _ok({
            'data': {
              'assignments': [
                {'id': 'late', 'title': 'Bài trễ', 'status': 'overdue'},
              ],
              'total': 51,
              'page_size': 50,
            },
          }),
        );

        final alerts = await repo().getAlerts(childId: _childId);

        expect(alerts.map((a) => a.targetId), ['late']);
        verifyNever(
          () => api.getAssignments(
            _childId,
            page: 3,
            pageSize: 50,
            status: 'overdue',
          ),
        );
      },
    );

    test('getAlerts should report partial instead of silent stop '
        'when pages exceed cap', () async {
      // Server báo total lớn, cap 200 trang chặn loop
      when(
        () => api.getAssignments(
          _childId,
          page: any(named: 'page'),
          pageSize: 50,
          status: 'overdue',
        ),
      ).thenAnswer(
        (_) async => _ok({
          'data': {
            'assignments': List.generate(
              50,
              (i) => {'id': 'a$i', 'status': 'not_started'},
            ),
            'total': 20000,
            'page_size': 50,
          },
        }),
      );

      final alerts = await repo().getAlerts(childId: _childId);

      final notice = alerts.single;
      expect(notice.type, ParentAlertType.announcement);
      expect(notice.childId, _childId);
      // Text do UI dựng theo locale; repository chỉ trả số liệu
      expect(notice.partialNotice, (loaded: 10000, total: 20000));
    });

    test(
      'getAlerts should not add partial notice when list complete',
      () async {
        when(
          () => api.getAssignments(
            _childId,
            page: 1,
            pageSize: 50,
            status: 'overdue',
          ),
        ).thenAnswer(
          (_) async => _ok({
            'data': {
              'assignments': [
                {'id': 'late', 'status': 'overdue'},
              ],
              'total': 1,
              'page_size': 50,
            },
          }),
        );

        final alerts = await repo().getAlerts(childId: _childId);

        expect(alerts.map((a) => a.targetId), ['late']);
      },
    );

    group('getHomeDashboard preview', () {
      void stubScheduleAndAssignments(String id) {
        // Repo gửi from/to + phân trang (backend mặc định chỉ 20 buổi)
        when(
          () => api.getSchedule(
            id,
            from: any(named: 'from'),
            to: any(named: 'to'),
            page: any(named: 'page'),
            pageSize: any(named: 'pageSize'),
          ),
        ).thenAnswer(
          (_) async => _ok({
            'data': {'upcoming_sessions': <dynamic>[]},
          }),
        );
        when(
          () => api.getAssignments(
            id,
            page: any(named: 'page'),
            pageSize: any(named: 'pageSize'),
            status: any(named: 'status'),
          ),
        ).thenAnswer(
          (_) async => _ok({
            'data': {'assignments': <dynamic>[], 'total': 0},
          }),
        );
      }

      test('should rethrow real child grades error '
          'instead of empty analytics', () async {
        stubScheduleAndAssignments(_childId);
        when(() => api.getGrades(_childId)).thenThrow(
          DioException(
            requestOptions: RequestOptions(),
            response: Response<dynamic>(
              requestOptions: RequestOptions(),
              statusCode: 500,
            ),
          ),
        );

        await expectLater(
          repo(preview: true).getHomeDashboard(childId: _childId),
          throwsA(isA<DioException>()),
        );
      });

      test(
        'should use real report for real child in all-children view',
        () async {
          stubScheduleAndAssignments(_childId);
          stubGrades({
            'final_grades': [
              {'class_name': 'Toán 6', 'weighted_average': 8.0},
            ],
          });

          final data = await repo(preview: true).getHomeDashboard();

          expect(data.selectedChildId, isNull);
          expect(data.analytics, isNotNull);
          expect(data.analytics!.childId, _childId);
          expect(data.analytics!.isPreview, isFalse);
          expect(data.analytics!.averageScore, 8.0);
        },
      );

      test('should rethrow real child error in all-children view', () async {
        stubScheduleAndAssignments(_childId);
        when(
          () => api.getGrades(_childId),
        ).thenThrow(DioException(requestOptions: RequestOptions()));

        await expectLater(
          repo(preview: true).getHomeDashboard(),
          throwsA(isA<DioException>()),
        );
      });

      group('demo list (no linked child)', () {
        const tungId = ParentHomeRepositoryImpl.studentTungId;
        const minhId = ParentHomeRepositoryImpl.studentMinhId;

        setUp(() {
          when(
            () => api.getChildren(),
          ).thenAnswer((_) async => _ok({'data': <dynamic>[]}));
          when(
            () => api.getGrades(tungId),
          ).thenThrow(DioException(requestOptions: RequestOptions()));
        });

        test('should not attach sample report to real-ID child '
            'in all-children view', () async {
          final data = await repo(preview: true).getHomeDashboard();

          expect(data.analytics, isNull);
        });

        test('should give sample report only to demo child', () async {
          final data = await repo(
            preview: true,
          ).getHomeDashboard(childId: minhId);

          expect(data.analytics, isNotNull);
          expect(data.analytics!.childId, minhId);
          expect(data.analytics!.isPreview, isTrue);
          verifyNever(() => api.getGrades(minhId));
        });
      });
    });
  });
}
