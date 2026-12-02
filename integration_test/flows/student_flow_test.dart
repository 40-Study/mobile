import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:study/features/auth/presentation/login_screen.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/lesson_detail_screen.dart';
import 'package:study/features/student/presentation/learning/quiz_result_screen.dart';
import 'package:study/features/student/presentation/learning/quiz_screen.dart';

import '../../test/integration/student/course_detail/t3_fixtures.dart'
    show courseJson, enrollmentJson, reviewPage;
import 'support/flow_app.dart';

const _tabs = ['home', 'learning', 'schedule', 'achievements', 'account'];

Map<String, Object?> _question(int n) => {
  'id': 'q$n',
  'question_text': 'Câu hỏi số $n',
  'question_type': 'single_choice',
  'answers': [
    {'id': 'q$n-a', 'answer_text': 'Đáp án đúng $n'},
    {'id': 'q$n-b', 'answer_text': 'Đáp án sai $n'},
  ],
};

void _stubCourse(FlowBackend backend) {
  final course = courseJson('c1', title: 'Khoá Toán', isEnrolled: true);
  final enrollment = {
    ...enrollmentJson('e1', courseId: 'c1', title: 'Khoá Toán', progress: 10),
    'course': course,
  };
  var submitted = false;
  Map<String, Object?> attempt() => {
    'id': 'at1',
    'attempt_id': 'at1',
    'percentage': 50,
    'is_passed': false,
    'completed_at': '2026-12-01T08:00:00Z',
  };
  backend
    ..reply('GET', '/api/enrollments', 200, ok([enrollment]))
    ..reply('GET', '/api/enrollments/:id', 200, ok(enrollment))
    ..reply('GET', '/api/courses/:id', 200, ok(course))
    ..reply('GET', '/api/courses/:id/sections', 200, ok(course['sections']))
    ..reply('GET', '/api/courses/:id/reviews', 200, ok(reviewPage([])))
    ..reply('GET', '/api/wishlist/ids', 200, ok({'course_ids': <String>[]}))
    ..reply(
      'GET',
      '/api/lessons/:id',
      200,
      ok({'id': 'l1-c1', 'title': 'Bài 1', 'contents': <Object>[]}),
    )
    ..reply(
      'GET',
      '/api/lessons/:id/quizzes',
      200,
      ok([
        {
          'id': 'quiz1',
          'title': 'Kiểm tra nhanh',
          'lesson_id': 'l1-c1',
          'time_limit_minutes': 5,
          'question_count': 2,
        },
      ]),
    )
    ..on(
      'GET',
      '/api/quizzes/:id/attempts',
      (_) => (200, ok(submitted ? [attempt()] : <Object>[])),
    )
    ..reply(
      'POST',
      '/api/quizzes/:id/start',
      200,
      ok({
        'attempt_id': 'at1',
        'time_limit_minutes': 5,
        'questions': [_question(1), _question(2)],
      }),
    )
    ..reply('POST', '/api/attempts/:id/save-answer', 200, ok(null))
    ..on('POST', '/api/quizzes/:id/submit', (_) {
      submitted = true;
      return (200, ok({'percentage': 50, 'time_spent_seconds': 9}));
    })
    ..reply(
      'GET',
      '/api/quizzes/:id/attempts/:attempt',
      200,
      ok({'answers': <Object>[]}),
    );
}

Future<void> _openQuiz(FlowApp app) async {
  await app.tapKey('student_nav_learning');
  await app.tapKey('my_course_e1');
  await app.waitFor(find.byType(CourseDetailScreen));
  await app.tapKey('lesson_preview_l1-c1');
  await app.waitFor(find.byType(LessonDetailScreen));
  await app.tapKey('lesson_tab_exercises');
  await app.tapKey('quiz_start_quiz1');
  await app.waitFor(find.byType(QuizScreen));
  await app.waitFor(find.text('Câu hỏi số 1'));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Student flow', () {
    testWidgets('should switch between all five tabs', (tester) async {
      final app = await FlowApp.start(tester);
      _stubCourse(app.backend);
      await app.loginAs('STUDENT', firstTab: 'student_nav_home');
      expect(app.isSelectedTab('student_nav_home'), isTrue);
      for (final tab in _tabs.reversed) {
        await app.tapKey('student_nav_$tab');
        expect(app.isSelectedTab('student_nav_$tab'), isTrue, reason: tab);
      }
      await app.stop();
    });

    testWidgets('should open course, lesson and quiz then submit answers', (
      tester,
    ) async {
      final app = await FlowApp.start(tester);
      _stubCourse(app.backend);
      await app.loginAs('STUDENT', firstTab: 'student_nav_home');
      await _openQuiz(app);

      await app.tapKey('quiz_answer_0_0');
      await app.tapKey('quiz_next');
      await app.waitFor(find.text('Câu hỏi số 2'));

      // Quay lại vẫn ở đúng câu trước
      await app.tapKey('quiz_previous');
      await app.waitFor(find.text('Câu hỏi số 1'));
      await app.tapKey('quiz_next');

      // Còn câu trống → phải xác nhận mới nộp
      await app.tapKey('quiz_submit');
      await app.tapKey('quiz_confirm_keep_working');
      expect(app.backend.callsTo('POST', '/api/quizzes/:id/submit'), isEmpty);

      await app.tapKey('quiz_answer_1_1');
      await app.tapKey('quiz_submit');
      await app.waitFor(find.byType(QuizResultScreen));
      final submits = app.backend.callsTo('POST', '/api/quizzes/:id/submit');
      expect(submits, hasLength(1));
      expect(submits.single.uri.path, '/api/quizzes/quiz1/submit');
      expect(submits.single.data, {
        'attempt_id': 'at1',
        'answers': [
          {
            'question_id': 'q1',
            'selected_answer_ids': ['q1-a'],
          },
          {
            'question_id': 'q2',
            'selected_answer_ids': ['q2-b'],
          },
        ],
      });
      final result = tester.widget<QuizResultScreen>(
        find.byType(QuizResultScreen),
      );
      expect(result.score, 50);

      await app.tapKey('quiz_result_back_to_lesson');
      await app.waitGone(find.byType(QuizResultScreen));
      await app.waitFor(find.byType(LessonDetailScreen));
      await app.stop();
    });

    testWidgets('should submit with unanswered question after confirm', (
      tester,
    ) async {
      final app = await FlowApp.start(tester);
      _stubCourse(app.backend);
      await app.loginAs('STUDENT', firstTab: 'student_nav_home');
      await _openQuiz(app);
      await app.tapKey('quiz_next');
      await app.tapKey('quiz_submit');
      await app.tapKey('quiz_confirm_submit');
      await app.waitFor(find.byType(QuizResultScreen));
      expect(
        app.backend.callsTo('POST', '/api/quizzes/:id/submit'),
        hasLength(1),
      );
      await app.stop();
    });

    testWidgets('should ask before leaving quiz', (tester) async {
      final app = await FlowApp.start(tester);
      _stubCourse(app.backend);
      await app.loginAs('STUDENT', firstTab: 'student_nav_home');
      await _openQuiz(app);
      await app.tapKey('quiz_close');
      await app.tapKey('quiz_exit_stay');
      expect(find.byType(QuizScreen), findsOneWidget);
      await app.tapKey('quiz_close');
      await app.tapKey('quiz_exit_confirm');
      await app.waitGone(find.byType(QuizScreen));
      expect(find.byType(LessonDetailScreen), findsOneWidget);
      expect(app.backend.callsTo('POST', '/api/quizzes/:id/submit'), isEmpty);
      await app.stop();
    });

    testWidgets('should log out only after confirmation', (tester) async {
      final app = await FlowApp.start(tester);
      _stubCourse(app.backend);
      await app.loginAs('STUDENT', firstTab: 'student_nav_home');
      await app.tapKey('student_nav_account');
      await app.scrollTap(app.key('logout_tile'));
      await app.tapKey('logout_cancel');
      expect(find.byType(LoginScreen), findsNothing);
      await app.scrollTap(app.key('logout_tile'));
      await app.tapKey('logout_confirm');
      await app.waitFor(find.byType(LoginScreen));
      expect(app.backend.callsTo('POST', '/api/auth/logout'), hasLength(1));
      await app.stop();
    });
  });
}
