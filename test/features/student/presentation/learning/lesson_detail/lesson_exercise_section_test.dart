import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_exercise_section.dart';
import 'package:study/features/student/presentation/learning/quiz_result_screen.dart';

const _lesson = LessonModel(id: 'lesson-1', title: 'Bài 1');
const _quizzes = [
  QuizModel(id: 'q1', title: 'Quiz một'),
  QuizModel(id: 'q2', title: 'Quiz hai'),
];

QuizProgress _progress(
  String quizId, {
  required bool verified,
  QuizAttemptMode mode = QuizAttemptMode.official,
  bool passed = true,
}) => QuizProgress(
  quizId: quizId,
  isVerified: verified,
  attempts: [
    QuizAttemptSummary(
      id: 'att-$quizId',
      mode: mode,
      percentage: 90,
      isPassed: passed,
      completedAt: DateTime.utc(2026, 11, 20),
    ),
  ],
);

Future<void> _pump(WidgetTester tester, LessonSuccess state) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: Scaffold(
        body: LessonExerciseSection(state: state, onQuizComplete: () {}),
      ),
    ),
  );
}

void main() {
  group('LessonExerciseSection', () {
    testWidgets('should count only server-verified official passes', (
      tester,
    ) async {
      await _pump(
        tester,
        LessonSuccess(
          lesson: _lesson,
          quizzes: _quizzes,
          quizProgressStatus: LessonQuizProgressStatus.success,
          quizProgress: {
            'q1': _progress('q1', verified: true),
            'q2': _progress(
              'q2',
              verified: true,
              mode: QuizAttemptMode.practice,
            ),
          },
        ),
      );

      expect(find.text('1/2 bài đã đạt'), findsOneWidget);
      expect(find.text('90% • Đạt'), findsOneWidget);
      expect(find.text('90% • Luyện tập'), findsOneWidget);
    });

    testWidgets('should show cached results as unsynced when offline', (
      tester,
    ) async {
      await _pump(
        tester,
        LessonSuccess(
          lesson: _lesson,
          quizzes: _quizzes,
          quizProgressStatus: LessonQuizProgressStatus.failure,
          quizProgress: {'q1': _progress('q1', verified: false)},
        ),
      );

      expect(find.text('0/2 bài đã đạt'), findsOneWidget);
      expect(find.text('90% • Chưa đồng bộ'), findsOneWidget);
      expect(find.text('90% • Đạt'), findsNothing);
      expect(find.textContaining('Không tải được kết quả'), findsOneWidget);
    });

    testWidgets('should open the selected practice attempt by its ID', (
      tester,
    ) async {
      final official = _progress('q1', verified: true).attempts.single;
      final practice = QuizAttemptSummary(
        id: 'practice-2',
        mode: QuizAttemptMode.practice,
        percentage: 75,
        isPassed: true,
        completedAt: DateTime.utc(2026, 11, 21),
      );
      await _pump(
        tester,
        LessonSuccess(
          lesson: _lesson,
          quizzes: const [QuizModel(id: 'q1', title: 'Quiz một')],
          quizProgressStatus: LessonQuizProgressStatus.success,
          quizProgress: {
            'q1': QuizProgress(
              quizId: 'q1',
              attempts: [official, practice],
              isVerified: true,
            ),
          },
        ),
      );
      expect(find.text('1/1 bài đã đạt'), findsOneWidget);
      await tester.tap(find.text('Xem điểm'));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey(official.id)), findsOneWidget);
      expect(find.text('Chính thức · 90%'), findsOneWidget);
      expect(find.text('Luyện tập · 75%'), findsOneWidget);
      expect(find.textContaining('official'), findsNothing);
      expect(find.textContaining('practice'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('practice-2')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<QuizResultScreen>(find.byType(QuizResultScreen))
            .attemptId,
        'practice-2',
      );
    });

    testWidgets('should not claim the lesson has no quiz when loading failed', (
      tester,
    ) async {
      await _pump(
        tester,
        const LessonSuccess(lesson: _lesson, quizzesUnavailable: true),
      );

      expect(find.text('Không tải được bài tập'), findsOneWidget);
      expect(find.text('Chưa có bài tập'), findsNothing);
      expect(find.text('100%'), findsNothing);
      expect(find.text('Thử lại'), findsOneWidget);
    });
  });
}
