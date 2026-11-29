import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/lesson_detail_screen.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_bottom_bar.dart';

class _LessonBloc extends MockBloc<LessonEvent, LessonState>
    implements LessonBloc {}

const _lesson = LessonModel(id: 'lesson-1', title: 'Bài 1');
const _quizzes = [
  QuizModel(id: 'q1', title: 'Quiz 1'),
  QuizModel(id: 'q2', title: 'Quiz 2'),
];

QuizProgress _passed(String quizId, {bool verified = true}) => QuizProgress(
  quizId: quizId,
  isVerified: verified,
  attempts: [
    QuizAttemptSummary(
      id: 'a-$quizId',
      mode: QuizAttemptMode.official,
      percentage: 90,
      isPassed: true,
      completedAt: DateTime(2026, 11, 20),
    ),
  ],
);

Finder _inDialog(String text) =>
    find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

void main() {
  setUpAll(() => registerFallbackValue(const LessonCompleted()));

  group('LessonDetailScreen next gate', () {
    late _LessonBloc bloc;

    setUp(() => bloc = _LessonBloc());

    Future<void> pump(WidgetTester tester, LessonSuccess state) async {
      when(() => bloc.state).thenReturn(state);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: BlocProvider<LessonBloc>.value(
            value: bloc,
            child: const LessonDetailScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tapFinish(WidgetTester tester) async {
      await tester.tap(find.text('Hoàn thành'));
      await tester.pumpAndSettle();
    }

    void expectNoCompletion() =>
        verifyNever(() => bloc.add(any(that: isA<LessonCompleted>())));

    testWidgets('should ask to finish exercises when quizzes are not passed', (
      tester,
    ) async {
      await pump(
        tester,
        LessonSuccess(
          lesson: _lesson,
          quizzes: _quizzes,
          quizProgress: {'q1': _passed('q1')},
        ),
      );

      await tapFinish(tester);

      expect(find.text('Chưa hoàn thành bài tập'), findsOneWidget);
      await tester.tap(_inDialog('Làm bài tập'));
      // Tab bài tập có spinner nên không pumpAndSettle
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(AlertDialog), findsNothing);
      expectNoCompletion();
    });

    testWidgets('should complete only after user confirms skipping quizzes', (
      tester,
    ) async {
      await pump(
        tester,
        const LessonSuccess(lesson: _lesson, quizzes: _quizzes),
      );

      await tapFinish(tester);
      await tester.tap(_inDialog('Bỏ qua'));
      await tester.pumpAndSettle();

      verify(() => bloc.add(any(that: isA<LessonCompleted>()))).called(1);
    });

    testWidgets('should not trust unverified cached passes', (tester) async {
      await pump(
        tester,
        LessonSuccess(
          lesson: _lesson,
          quizzes: _quizzes,
          quizProgress: {
            'q1': _passed('q1', verified: false),
            'q2': _passed('q2', verified: false),
          },
        ),
      );

      await tapFinish(tester);

      expect(find.text('Chưa hoàn thành bài tập'), findsOneWidget);
    });

    testWidgets('should complete directly when server verified all quizzes', (
      tester,
    ) async {
      await pump(
        tester,
        LessonSuccess(
          lesson: _lesson,
          quizzes: _quizzes,
          quizProgress: {'q1': _passed('q1'), 'q2': _passed('q2')},
        ),
      );

      await tapFinish(tester);

      expect(find.text('Chưa hoàn thành bài tập'), findsNothing);
      verify(() => bloc.add(any(that: isA<LessonCompleted>()))).called(1);
    });

    testWidgets('should not complete when the quiz list failed to load', (
      tester,
    ) async {
      await pump(
        tester,
        const LessonSuccess(lesson: _lesson, quizzesUnavailable: true),
      );

      await tapFinish(tester);

      expect(find.text('Chưa hoàn thành bài tập'), findsNothing);
      expectNoCompletion();
    });

    testWidgets('should ignore taps while completion is in flight', (
      tester,
    ) async {
      await pump(
        tester,
        const LessonSuccess(lesson: _lesson, isCompleting: true),
      );

      await tapFinish(tester);

      expectNoCompletion();
    });
  });

  group('LessonBottomBar', () {
    Future<void> pumpBar(
      WidgetTester tester, {
      required int index,
      required int total,
      required Locale locale,
    }) => tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: Scaffold(
          body: LessonBottomBar(
            currentIndex: index,
            totalLessons: total,
            onPrevious: () {},
            onNext: () {},
          ),
        ),
      ),
    );

    testWidgets('should render English labels on en', (tester) async {
      await pumpBar(tester, index: 0, total: 3, locale: const Locale('en'));
      expect(find.text('Previous'), findsOneWidget);
      expect(find.text('Course start'), findsOneWidget);
      expect(find.text('Lesson'), findsOneWidget);
      expect(find.text('Next lesson'), findsOneWidget);
      expect(find.text('1/3'), findsOneWidget);

      await pumpBar(tester, index: 2, total: 3, locale: const Locale('en'));
      expect(find.text('Previous lesson'), findsOneWidget);
      expect(find.text('Finish'), findsOneWidget);
      expect(find.textContaining('Bài'), findsNothing);
    });

    testWidgets('should keep Vietnamese labels on vi', (tester) async {
      await pumpBar(tester, index: 1, total: 3, locale: const Locale('vi'));
      expect(find.text('Bài học trước'), findsOneWidget);
      expect(find.text('Bài tiếp theo'), findsOneWidget);
    });
  });
}
