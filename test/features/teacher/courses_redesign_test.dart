import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/course_api.dart';
import 'package:study/features/teacher/data/course_discussions.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_contest_result_screen.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_discussions_screen.dart';
import 'package:study/features/teacher/presentation/courses/exercise_editor_screen.dart';
import 'package:study/features/teacher/presentation/courses/quiz_editor_screen.dart';
import 'package:study/features/teacher/presentation/courses/teacher_course_members_screen.dart';
import 'package:study/features/teacher/presentation/courses/teacher_course_reviews_screen.dart';

class _Api extends TeacherApi {
  _Api() : super(dio: Dio());
  final requests = <String>[];
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    requests.add('$path:${query?['page'] ?? ''}');
    final second = query?['page'] == 2;
    return {
      'data': switch (path) {
        '/discussions/post' => {
          'title': 'Câu hỏi',
          'content': 'Nội dung câu hỏi',
          'comments': [
            {
              'author_name': 'Thầy An',
              'author_id': 'teacher',
              'content': 'Trả lời giáo viên',
            },
          ],
        },
        '/courses/c/sections/' => [
          {
            'id': 's',
            'lessons': [
              {'id': 'l', 'title': 'Bài trong khoá'},
            ],
          },
        ],
        '/lessons/l/discussions' => {
          'posts': [
            {
              'id': 'p',
              'slug': 'post',
              'title': 'Câu hỏi trong khoá',
              'reply_count': 0,
            },
          ],
          'total': 1,
        },
        '/courses/c/enrollments' => {
          'enrollments': [
            if (!second)
              {
                'user_name': 'Đang học',
                'user_id': 'a',
                'progress_percentage': 64,
              }
            else
              {'user_name': 'Hoàn tất', 'completed_at': '2026-12-01'},
          ],
          // Filter phải đọc đủ dữ liệu trước khi chọn trạng thái.
          'total': 2,
        },
        '/courses/c/reviews' => {
          'data': [
            {
              'user_name': 'Người học',
              'rating': second ? 4 : 5,
              'comment': second ? 'Trang hai' : 'Trang đầu',
            },
          ],
          'total': 2,
          'average_rating': 4.5,
          'rating_counts': {'5': 1, '4': 1},
        },
        '/contests/k/leaderboard' => {
          'items': [
            {
              'rank': second ? 2 : 1,
              'user_name': second ? 'Hạng hai' : 'Hạng nhất',
              'score': second ? '10' : '20',
              'total_points': '20',
              'time_spent_seconds': 50,
            },
          ],
          'total_count': 2,
        },
        '/quizzes/q' => {
          'id': 'q',
          'title': 'Quiz',
          'pass_percentage': 70,
          'questions': [
            {
              'id': 'question',
              'question_text': 'Câu hỏi',
              'answers': [
                {'answer_text': 'Đáp án đúng', 'is_correct': true},
                {'answer_text': 'Đáp án sai', 'is_correct': false},
              ],
            },
          ],
        },
        '/exercises/e' => {
          'id': 'e',
          'title': 'Bài tập',
          'description': 'Đề bài mẫu',
        },
        '/exercises/e/testcases' => [
          {'input': '2 4', 'expected_output': '-2', 'is_hidden': true},
        ],
        _ => <dynamic>[],
      },
    };
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    throw const FormatException('Không gửi được trả lời');
  }
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Teacher course pagination', () {
    test('should read subsequent pages before filtering enrollments', () async {
      final api = _Api();
      final result = await teacherCoursePages(
        api,
        '/courses/c/enrollments',
        keys: ['enrollments'],
      );
      expect(teacherList(result['rows']).length, 2);
      expect(api.requests, contains('/courses/c/enrollments:2'));
    });
    test('should scope discussions through course lessons only', () async {
      final api = _Api();
      final posts = await teacherCourseDiscussions(api, 'c');
      expect(posts.single['lesson_title'], 'Bài trong khoá');
      expect(api.requests, [
        '/courses/c/sections/:',
        '/lessons/l/discussions:1',
      ]);
    });
  });
  group('Teacher courses redesign', () {
    testWidgets('should filter learners fetched from later pages', (
      tester,
    ) async {
      await _pump(
        tester,
        TeacherCourseMembersScreen(api: _Api(), courseId: 'c'),
      );
      await tester.tap(find.widgetWithText(ChoiceChip, 'Hoàn thành'));
      await tester.pumpAndSettle();
      expect(find.text('Hoàn tất'), findsOneWidget);
      expect(
        find.text('Đang học').evaluate().where((e) => e.widget is Text).length,
        1,
      );
    });
    testWidgets('should filter reviews across all pages', (tester) async {
      await _pump(
        tester,
        TeacherCourseReviewsScreen(api: _Api(), courseId: 'c'),
      );
      await tester.tap(find.widgetWithText(ChoiceChip, '4★'));
      await tester.pumpAndSettle();
      expect(find.text('Trang hai'), findsOneWidget);
      expect(find.text('Trang đầu'), findsNothing);
    });
    testWidgets('should calculate ranking statistics from all pages', (
      tester,
    ) async {
      await _pump(
        tester,
        TeacherContestResultScreen(api: _Api(), contestId: 'k'),
      );
      expect(find.text('Hạng nhất'), findsOneWidget);
      expect(find.text('Hạng hai'), findsOneWidget);
      expect(find.textContaining('15.0', findRichText: true), findsOneWidget);
    });
    testWidgets(
      'should label teacher replies and preserve failed reply draft',
      (tester) async {
        await _pump(
          tester,
          TeacherDiscussionScreen(
            api: _Api(),
            slug: 'post',
            teacherId: 'teacher',
          ),
        );
        expect(find.textContaining('Giáo viên'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'Bản nháp trả lời');
        await tester.tap(find.text('Gửi trả lời'));
        await tester.pumpAndSettle();
        expect(find.text('Bản nháp trả lời'), findsOneWidget);
        expect(find.text('Không gửi được trả lời'), findsOneWidget);
      },
    );
    testWidgets('should show correct quiz answer without expanding question', (
      tester,
    ) async {
      await _pump(
        tester,
        TeacherQuizEditorScreen(
          api: _Api(),
          courseId: 'c',
          lessonId: 'l',
          quizId: 'q',
        ),
      );
      expect(find.text('Đáp án đúng'), findsOneWidget);
      expect(find.text('Đáp án sai'), findsNothing);
    });
    testWidgets('should separate exercise statement and hidden testcase tabs', (
      tester,
    ) async {
      await _pump(
        tester,
        TeacherExerciseEditorScreen(api: _Api(), exerciseId: 'e'),
      );
      expect(find.text('Đề bài mẫu'), findsOneWidget);
      await tester.tap(find.widgetWithText(Tab, 'Testcase'));
      await tester.pumpAndSettle();
      expect(find.textContaining('2 4 → -2'), findsOneWidget);
      expect(find.text('Ẩn với học viên'), findsOneWidget);
    });
    testWidgets('should keep course discussions scoped when changing filter', (
      tester,
    ) async {
      final api = _Api();
      await _pump(tester, TeacherDiscussionsScreen(api: api, courseId: 'c'));
      expect(find.text('Câu hỏi trong khoá'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Tất cả'));
      await tester.pumpAndSettle();
      expect(api.requests.any((p) => p.startsWith('/discussions:')), isFalse);
    });
  });
}
