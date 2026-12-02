import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/presentation/insights/tabs/insights_scores_tab.dart';
import 'package:study/features/parent/presentation/learning/class_detail/parent_class_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/course_detail/parent_course_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/recommended_courses/parent_recommended_courses_screen.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';

import '../../support/fake_parent_api.dart';

const _child = 'child-1';
const _base = '/api/parent/children/$_child';

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(1080, 6000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(home));
  await tester.pumpAndSettle();
}

void main() {
  late FakeParentAdapter adapter;
  late FakeReply Function(dynamic) reply;

  ParentLearningRepositoryImpl repo() => ParentLearningRepositoryImpl(
    apiClient: fakeParentApi(adapter),
    enablePreviewFallback: true,
  );

  setUp(() {
    reply = (_) => error(500, 'ERR_INTERNAL');
    adapter = FakeParentAdapter((o) => reply(o));
  });

  group('ParentClassDetailScreen', () {
    testWidgets('should render real teacher, sessions and attendance', (
      tester,
    ) async {
      reply = (_) => ok({
        'id': 'cls-1',
        'name': 'Python cơ bản',
        'status': 'active',
        'teacher': {'instructor_id': 'gv-1', 'name': 'Cô Hoa'},
        'sessions': [
          {
            'id': 's1',
            'title': 'Buổi 1',
            'start_time': '2026-11-01T12:00:00Z',
            'end_time': '2026-11-01T13:30:00Z',
            'status': 'completed',
            'attendance_status': 'late',
          },
        ],
        'grades': const <Object>[],
        'attendance': {'total_sessions': 1, 'present': 0, 'late': 1},
      });

      await _pump(
        tester,
        ParentClassDetailScreen(
          classId: 'cls-1',
          childId: _child,
          childName: 'An',
          repository: repo(),
        ),
      );

      expect(find.text('Python cơ bản'), findsOneWidget);
      expect(find.text('Cô Hoa'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      // Chưa có điểm => không hiện 0.0 như điểm thật
      expect(find.text('—'), findsOneWidget);
      // Buổi đã điểm danh → hiện điểm danh của con thay trạng thái buổi
      expect(find.text('Đi muộn'), findsOneWidget);
      // Có instructor_id => nút nhắn giáo viên bật (mở chat 1-1)
      final message = find.widgetWithText(TextButton, 'Nhắn tin');
      expect(tester.widget<TextButton>(message).onPressed, isNotNull);
      expect(find.text('Nhắn tin (Chưa khả dụng)'), findsNothing);
      // Không còn câu "hệ thống chưa cung cấp" khi đã có dữ liệu
      expect(find.textContaining('chưa cung cấp'), findsNothing);
    });

    testWidgets('should show localized error on 403, not raw exception', (
      tester,
    ) async {
      reply = (_) => error(403, 'ERR_CHILD_PERMISSION_DENIED');

      await _pump(
        tester,
        ParentClassDetailScreen(
          classId: 'cls-1',
          childId: _child,
          childName: 'An',
          repository: repo(),
        ),
      );

      expect(
        find.text('Bạn chưa được cấp quyền xem thông tin này của con.'),
        findsOneWidget,
      );
      expect(find.textContaining('DioException'), findsNothing);
    });

    testWidgets('should show not found on 404', (tester) async {
      reply = (_) => error(404, 'ERR_NOT_FOUND');

      await _pump(
        tester,
        ParentClassDetailScreen(
          classId: 'cls-x',
          childId: _child,
          childName: 'An',
          repository: repo(),
        ),
      );

      expect(find.text('Không tìm thấy lớp học'), findsOneWidget);
    });
  });

  group('InsightsScoresTab', () {
    testWidgets('should render real metrics and reload on period change', (
      tester,
    ) async {
      reply = (o) => ok({
        'period': o.queryParameters['period'],
        'metrics': {
          'average_score': {'value': 72.5, 'previous': 85, 'trend': 'down'},
          'submitted_count': {'value': 3},
          'overdue_count': {'value': 2},
          'attendance_rate': {'value': null, 'trend': 'flat'},
        },
        'series': const <Object>[],
        'notes': ['Có 2 bài tập đã quá hạn mà con chưa nộp.'],
      });

      await _pump(
        tester,
        Scaffold(
          body: InsightsScoresTab(childId: _child, repository: repo()),
        ),
      );

      expect(adapter.requests.single.path, '$_base/insights');
      expect(adapter.requests.single.queryParameters['period'], 'week');
      expect(find.text('72,5%'), findsOneWidget);
      expect(find.text('Kỳ trước: 85%'), findsOneWidget);
      expect(
        find.text('Có 2 bài tập đã quá hạn mà con chưa nộp.'),
        findsOneWidget,
      );
      expect(find.textContaining('Chưa có'), findsNothing);
      expect(find.textContaining('DỮ LIỆU DEMO'), findsNothing);
      // Không có nút chia sẻ/PDF/đặt lịch giả
      expect(find.textContaining('Chưa khả dụng'), findsNothing);
      expect(find.byIcon(Icons.share_outlined), findsNothing);

      await tester.tap(find.text('4 tuần gần nhất'));
      await tester.pumpAndSettle();

      expect(adapter.requests.last.queryParameters['period'], 'month');
    });
  });

  group('ParentRecommendedCoursesScreen', () {
    testWidgets('should render real courses without fake AI match', (
      tester,
    ) async {
      reply = (_) => ok({
        'items': [
          {
            'id': 'c1',
            'title': 'Python nâng cao',
            'price': '300000',
            'total_lessons': 10,
            'instructor': {'name': 'Thầy Nam'},
            'category': {'name': 'Lập trình'},
            'reason': 'Cùng chủ đề Lập trình với khoá con đang học.',
          },
        ],
      });

      await _pump(
        tester,
        ParentRecommendedCoursesScreen(
          childId: _child,
          childName: 'An',
          repository: repo(),
        ),
      );

      expect(find.text('Python nâng cao'), findsOneWidget);
      expect(
        find.text('Cùng chủ đề Lập trình với khoá con đang học.'),
        findsOneWidget,
      );
      expect(find.textContaining('10 bài học'), findsOneWidget);
      expect(find.textContaining('Phù hợp'), findsNothing);
      expect(find.textContaining('DỮ LIỆU DEMO'), findsNothing);
      // Không có nút chia sẻ/PDF/đặt lịch giả
      expect(find.textContaining('Chưa khả dụng'), findsNothing);
      expect(find.byIcon(Icons.share_outlined), findsNothing);
    });
  });

  group('ParentCourseDetailScreen', () {
    testWidgets('should render detail from recommended DTO', (tester) async {
      reply = (_) => ok({
        'items': [
          {
            'id': 'c1',
            'title': 'Python nâng cao',
            'short_description': 'Hàm, lớp và module',
            'price': 300000,
            'level': 'intermediate',
            'total_lessons': 10,
            'total_students': 25,
            'total_reviews': 0,
            'instructor': {'name': 'Thầy Nam'},
            'reason': 'Khoá học được nhiều học viên chọn (25 học viên).',
            'objectives': ['Viết class Python'],
          },
        ],
      });

      await _pump(
        tester,
        ParentCourseDetailScreen(
          courseId: 'c1',
          childName: 'An',
          childId: _child,
          repository: repo(),
        ),
      );

      expect(adapter.requests.single.path, '$_base/recommended-courses');
      expect(find.text('Python nâng cao'), findsOneWidget);
      expect(find.text('Trung cấp'), findsOneWidget);
      expect(find.text('Viết class Python'), findsOneWidget);
      expect(find.text('25 học viên'), findsOneWidget);
      // Field mẫu không có trong DTO => không hiện cam kết/AI giả
      expect(find.textContaining('Cam kết 40Study'), findsNothing);
      expect(find.text('AI Sư phạm'), findsNothing);
      expect(find.textContaining('60%'), findsNothing);
    });

    testWidgets('should show no-data state when course is not recommended', (
      tester,
    ) async {
      reply = (_) => ok({'items': const <Object>[]});

      await _pump(
        tester,
        ParentCourseDetailScreen(
          courseId: 'missing',
          childName: 'An',
          childId: _child,
          repository: repo(),
        ),
      );

      expect(
        find.text('Chưa có dữ liệu khóa học gợi ý cho con.'),
        findsOneWidget,
      );
    });
  });
}
