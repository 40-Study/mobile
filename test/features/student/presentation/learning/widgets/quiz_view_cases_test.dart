import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_event.dart';
import 'package:study/features/student/bloc/quiz/quiz_state.dart';
import 'package:study/features/student/data/models/quiz_question_model.dart';
import 'package:study/features/student/presentation/learning/widgets/quiz/quiz_view.dart';

import '../../../../../integration/student/support/student_it_harness.dart';

class _QuizBloc extends MockBloc<QuizEvent, QuizState> implements QuizBloc {}

QuizQuestionModel _q(String id, String text, {String type = 'single_choice'}) =>
    QuizQuestionModel(
      id: id,
      question: text,
      questionType: type,
      answers: const [
        QuizAnswerModel(id: 'a', answerText: 'Đáp án A'),
        QuizAnswerModel(id: 'b', answerText: 'Đáp án B'),
      ],
    );

QuizReady _ready({
  int current = 1,
  Map<int, Set<int>> answers = const {},
  Set<int> flagged = const {},
  int minutes = 5,
  String text = 'Câu hỏi?',
  String type = 'single_choice',
}) => QuizReady(
  quizId: 'quiz',
  attemptId: 'att',
  questions: [
    _q('q1', text, type: type),
    _q('q2', text, type: type),
  ],
  currentIndex: current,
  answers: answers,
  timeLimitMinutes: minutes,
  flaggedQuestions: flagged,
);

// Header có Timer.periodic nên không pumpAndSettle
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() => registerFallbackValue(const QuizSubmitted()));

  group('QuizView', () {
    late _QuizBloc bloc;

    setUp(() => bloc = _QuizBloc());

    Future<void> pump(
      WidgetTester tester,
      QuizReady state, {
      Locale locale = const Locale('vi'),
      ThemeMode theme = ThemeMode.light,
    }) async {
      when(() => bloc.state).thenReturn(state);
      await tester.pumpWidget(
        studentApp(
          BlocProvider<QuizBloc>.value(
            value: bloc,
            child: const QuizView(quizId: 'quiz', title: 'Quiz', duration: 5),
          ),
          locale: locale,
          themeMode: theme,
        ),
      );
      await _settle(tester);
    }

    testWidgets('should confirm before submitting with unanswered questions', (
      tester,
    ) async {
      await pump(
        tester,
        _ready(
          answers: {
            0: {1},
          },
          flagged: {0},
        ),
      );

      await tester.tap(find.text('Nộp bài'));
      await _settle(tester);
      expect(
        find.textContaining(
          'Bạn còn 1 câu chưa trả lời và 1 câu đang đánh dấu',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Làm tiếp'));
      await _settle(tester);
      verifyNever(() => bloc.add(any(that: isA<QuizSubmitted>())));

      await tester.tap(find.text('Nộp bài'));
      await _settle(tester);
      await tester.tap(find.text('Nộp bài ngay'));
      await _settle(tester);
      verify(() => bloc.add(any(that: isA<QuizSubmitted>()))).called(1);
    });

    testWidgets('should submit directly when all answered and none flagged', (
      tester,
    ) async {
      await pump(
        tester,
        _ready(
          answers: {
            0: {0},
            1: {1},
          },
        ),
      );

      await tester.tap(find.text('Nộp bài'));
      await _settle(tester);

      expect(find.byType(AlertDialog), findsNothing);
      verify(() => bloc.add(any(that: isA<QuizSubmitted>()))).called(1);
    });

    testWidgets('should auto-submit exactly once when time runs out', (
      tester,
    ) async {
      await pump(tester, _ready(minutes: 1));

      await tester.pump(const Duration(seconds: 59));
      verifyNever(() => bloc.add(any(that: isA<QuizSubmitted>())));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      verify(() => bloc.add(any(that: isA<QuizSubmitted>()))).called(1);
    });

    testWidgets('should warn before exiting that progress is not saved', (
      tester,
    ) async {
      await pump(tester, _ready());

      await tester.tap(find.byTooltip('Thoát'));
      await _settle(tester);

      expect(find.text('Thoát bài kiểm tra?'), findsOneWidget);
      expect(
        find.text('Tiến độ làm bài của bạn sẽ không được lưu.'),
        findsOneWidget,
      );
    });

    Future<List<String>> layoutFailures(
      WidgetTester tester,
      Iterable<MapEntry<String, Size>> viewports,
    ) async {
      final longText = '${'Câu hỏi rất dài có dấu 🧮 ' * 40}<script>x</script>';
      final failures = <String>[];
      for (final type in ['single_choice', 'multiple_choice']) {
        for (final scale in [1.0, 1.3, 2.0]) {
          for (final entry in viewports) {
            setViewport(tester, entry.value, textScale: scale);
            // Tree mới mỗi lần: overflow chỉ báo 1 lần / RenderFlex
            await tester.pumpWidget(const SizedBox());
            await pump(
              tester,
              _ready(
                text: longText,
                type: type,
                answers: {
                  0: {0},
                },
              ),
              theme: scale == 2.0 ? ThemeMode.dark : ThemeMode.light,
            );
            final error = tester.takeException();
            if (error != null) {
              failures.add('$type ${entry.key}@$scale: $error');
            }
          }
        }
      }
      return failures;
    }

    testWidgets('should lay out from 390 to 1024 at text scale 1-2 and dark', (
      tester,
    ) async {
      final viewports = kStudentViewports.entries.where(
        (e) => !{'small-320', 'android-360'}.contains(e.key),
      );
      expect(await layoutFailures(tester, viewports), isEmpty);
    });

    testWidgets('should lay out on 320 and 360 viewports', (tester) async {
      final viewports = kStudentViewports.entries.where(
        (e) => {'small-320', 'android-360'}.contains(e.key),
      );
      expect(await layoutFailures(tester, viewports), isEmpty);
    });

    testWidgets('should show quiz controls in English on en locale', (
      tester,
    ) async {
      await pump(tester, _ready(), locale: const Locale('en'));

      expect(find.text('Nộp bài'), findsNothing);
      expect(find.text('Trước'), findsNothing);
      expect(find.textContaining('Câu 2/2'), findsNothing);
      expect(find.text('Submit'), findsOneWidget);
      expect(find.text('Previous'), findsOneWidget);
      expect(find.textContaining('Question 2/2'), findsOneWidget);
    });
  });
}
