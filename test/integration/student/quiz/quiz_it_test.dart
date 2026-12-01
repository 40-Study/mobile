import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart';
import 'package:study/features/student/presentation/learning/quiz_result_screen.dart';
import 'package:study/features/student/presentation/learning/quiz_screen.dart';

import '../lesson/t4_fixture.dart';
import '../support/student_it_harness.dart';

const _startPath = '/api/quizzes/t4-quiz/start';
const _submitPath = '/api/quizzes/t4-quiz/submit';
const _reviewPath = '/api/quizzes/t4-quiz/attempts/t4-attempt';

Map<String, Object?> _startData({bool empty = false}) => {
  'attempt_id': 't4-attempt',
  'time_limit_minutes': 5,
  'questions': [
    if (!empty)
      {
        'id': 'q1',
        'question_text': 'Hai cộng hai bằng mấy?',
        'question_type': 'single_choice',
        'answers': [
          {'id': 'a1', 'answer_text': 'Bốn'},
          {'id': 'a2', 'answer_text': 'Năm'},
        ],
      },
  ],
};

// Pump hữu hạn vì header quiz dùng Timer.periodic.
Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('QuizScreen', () {
    late FakeBackend backend;

    setUp(() => backend = FakeBackend());

    tearDown(() => GetIt.instance.reset());

    Future<void> pumpQuiz(WidgetTester tester) async {
      // Tạo repository trong zone của test: secure storage queue (nhớ lượt
      // dở) phải chạy trên microtask của fake async
      final repository = await t4Repository(backend);
      GetIt.instance.registerFactory<QuizBloc>(() => QuizBloc(repository));
      await tester.pumpWidget(
        studentApp(const QuizScreen(quizId: 't4-quiz', title: 'Kiểm tra T4')),
      );
      await _pumpFrames(tester);
    }

    testWidgets('should submit answer IDs and display HTTP result review', (
      tester,
    ) async {
      backend
        ..reply('POST', _startPath, 200, ok(_startData()))
        ..reply(
          'POST',
          _submitPath,
          200,
          ok({'percentage': 100, 'time_spent_seconds': 12}),
        )
        ..reply(
          'GET',
          _reviewPath,
          200,
          ok({
            'answers': [
              {
                'question_id': 'q1',
                'selected_answer_ids': ['a1'],
                'correct_answer_ids': ['a1'],
                'is_correct': true,
                'points_earned': 1,
                'explanation': '2 + 2 = 4',
              },
            ],
          }),
        );
      await pumpQuiz(tester);
      expect(backend.callsTo('POST', _startPath), hasLength(1));
      expect(find.text('Hai cộng hai bằng mấy?'), findsOneWidget);
      await tester.tap(find.text('Bốn'));
      await _pumpFrames(tester);
      await tester.tap(find.text('Nộp bài'));
      await _pumpFrames(tester);

      expect(backend.callsTo('POST', _submitPath).single.data, {
        'attempt_id': 't4-attempt',
        'answers': [
          {
            'question_id': 'q1',
            'selected_answer_ids': ['a1'],
          },
        ],
      });
      expect(backend.callsTo('GET', _reviewPath), hasLength(1));
      final result = tester.widget<QuizResultScreen>(
        find.byType(QuizResultScreen),
      );
      expect(result.attemptId, 't4-attempt');
      expect(result.score, 100);
      expect(result.correct, 1);
      expect(result.timeSpentSeconds, 12);
      expect(find.text('2 + 2 = 4'), findsOneWidget);
      expectNoRenderErrors(tester);
    });

    testWidgets('should show empty quiz error for zero HTTP questions', (
      tester,
    ) async {
      backend.reply('POST', _startPath, 200, ok(_startData(empty: true)));
      await pumpQuiz(tester);

      expect(backend.callsTo('POST', _startPath), hasLength(1));
      expect(find.text('Không có câu hỏi'), findsOneWidget);
      expect(backend.callsTo('POST', _submitPath), isEmpty);
      expect(find.byType(QuizResultScreen), findsNothing);
      expectNoRenderErrors(tester);
    });

    testWidgets('should show expired session for start HTTP 401', (
      tester,
    ) async {
      backend.reply('POST', _startPath, 401, err('UNAUTHORIZED'));
      await pumpQuiz(tester);

      expect(backend.callsTo('POST', _startPath), hasLength(1));
      expect(
        find.text('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'),
        findsOneWidget,
      );
      expect(backend.callsTo('POST', _submitPath), isEmpty);
      expect(find.byType(QuizResultScreen), findsNothing);
      expectNoRenderErrors(tester);
    });

    testWidgets(
      'should show expired session without score on submit HTTP 401',
      (tester) async {
        backend
          ..reply('POST', _startPath, 200, ok(_startData()))
          ..reply('POST', _submitPath, 401, err('UNAUTHORIZED'));
        await pumpQuiz(tester);
        await tester.tap(find.text('Bốn'));
        await _pumpFrames(tester);
        await tester.tap(find.text('Nộp bài'));
        await _pumpFrames(tester);

        expect(backend.callsTo('POST', _submitPath).single.data, {
          'attempt_id': 't4-attempt',
          'answers': [
            {
              'question_id': 'q1',
              'selected_answer_ids': ['a1'],
            },
          ],
        });
        expect(
          find.text('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'),
          findsOneWidget,
        );
        expect(backend.callsTo('GET', _reviewPath), isEmpty);
        expect(find.byType(QuizResultScreen), findsNothing);
        expectNoRenderErrors(tester);
      },
    );
  });
}
