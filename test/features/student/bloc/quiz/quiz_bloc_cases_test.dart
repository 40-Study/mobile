import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_event.dart';
import 'package:study/features/student/bloc/quiz/quiz_state.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/data/models/quiz_question_model.dart';
import 'package:study/features/student/data/models/quiz_review_item_model.dart';
import 'package:study/features/student/data/models/quiz_submit_result.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Repo extends Mock implements StudentRepository {}

const _single = QuizQuestionModel(
  id: 'q1',
  answers: [
    QuizAnswerModel(id: 'a1'),
    QuizAnswerModel(id: 'a2'),
  ],
);
const _multi = QuizQuestionModel(
  id: 'q2',
  questionType: 'multiple_choice',
  answers: [
    QuizAnswerModel(id: 'b1'),
    QuizAnswerModel(id: 'b2'),
    QuizAnswerModel(id: 'b3'),
  ],
);

typedef _Started = ({
  String attemptId,
  List<QuizQuestionModel> questions,
  int timeLimitMinutes,
});

const _started = (
  attemptId: 'att-1',
  questions: [_single, _multi, _single],
  timeLimitMinutes: 5,
);

Future<void> _tick() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  group('QuizBloc', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      when(
        () => repo.startQuiz('quiz'),
      ).thenAnswer((_) async => const Result.success(_started));
    });

    Future<QuizBloc> ready() async {
      final bloc = QuizBloc(repo)..add(const QuizStarted('quiz'));
      await _tick();
      return bloc;
    }

    test('should replace single choice and toggle multiple choice', () async {
      final bloc = await ready();
      bloc
        ..add(const QuizAnswerSelected(0, 0))
        ..add(const QuizAnswerSelected(0, 1))
        ..add(const QuizAnswerSelected(1, 0))
        ..add(const QuizAnswerSelected(1, 2))
        ..add(const QuizAnswerSelected(1, 0));
      await _tick();

      final state = bloc.state as QuizReady;
      expect(state.answers[0], {1});
      expect(state.answers[1], {2});
      expect(state.answeredCount, 2);
      await bloc.close();
    });

    test(
      'should drop multi-choice entry when the last option is cleared',
      () async {
        final bloc = await ready();
        bloc
          ..add(const QuizAnswerSelected(1, 1))
          ..add(const QuizAnswerSelected(1, 1));
        await _tick();

        final state = bloc.state as QuizReady;
        expect(state.answers.containsKey(1), isFalse);
        expect(state.progress, 0);
        await bloc.close();
      },
    );

    test('should ignore go-to and flag outside question range', () async {
      final bloc = await ready();
      bloc
        ..add(const QuizGoToQuestion(2))
        ..add(const QuizGoToQuestion(3))
        ..add(const QuizGoToQuestion(-1))
        ..add(const QuizQuestionFlagToggled(9));
      await _tick();

      final state = bloc.state as QuizReady;
      expect(state.currentIndex, 2);
      expect(state.isLastQuestion, isTrue);
      expect(state.flaggedQuestions, isEmpty);
      await bloc.close();
    });

    test(
      'should submit an empty answer list when nothing is answered',
      () async {
        when(() => repo.submitQuiz('quiz', 'att-1', any())).thenAnswer(
          (_) async => const Result.success(QuizSubmitResult(percentage: 0)),
        );
        when(
          () => repo.getQuizAttemptReview('quiz', 'att-1', any()),
        ).thenAnswer(
          (_) async => const Result.success(<QuizReviewItemModel>[]),
        );
        final bloc = await ready();
        bloc.add(const QuizSubmitted());
        await _tick();

        final sent =
            verify(
                  () => repo.submitQuiz('quiz', 'att-1', captureAny()),
                ).captured.single
                as List;
        expect(sent, isEmpty);
        final done = bloc.state as QuizCompleted;
        expect(done.correctCount, 0);
        expect(done.totalCount, 3);
        await bloc.close();
      },
    );

    test('should submit only once when submit is tapped twice', () async {
      final gate = Completer<ApiResult<QuizSubmitResult>>();
      when(
        () => repo.submitQuiz('quiz', 'att-1', any()),
      ).thenAnswer((_) => gate.future);
      when(
        () => repo.getQuizAttemptReview('quiz', 'att-1', any()),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final bloc = await ready();
      bloc
        ..add(const QuizSubmitted())
        ..add(const QuizSubmitted());
      await _tick();
      gate.complete(const Result.success(QuizSubmitResult(percentage: 66.7)));
      await _tick();

      verify(() => repo.submitQuiz('quiz', 'att-1', any())).called(1);
      // Review lỗi → suy số câu đúng từ % server
      final done = bloc.state as QuizCompleted;
      expect(done.score, 66.7);
      expect(done.correctCount, 2);
      await bloc.close();
    });

    test('should apply only the latest start when started twice', () async {
      final first = Completer<ApiResult<_Started>>();
      var calls = 0;
      when(() => repo.startQuiz('quiz')).thenAnswer((_) {
        calls++;
        return calls == 1
            ? first.future
            : Future.value(
                const Result.success((
                  attemptId: 'att-2',
                  questions: [_single],
                  timeLimitMinutes: 3,
                )),
              );
      });
      final bloc = QuizBloc(repo)
        ..add(const QuizStarted('quiz'))
        ..add(const QuizStarted('quiz'));
      await _tick();
      first.complete(const Result.success(_started));
      await _tick();

      expect((bloc.state as QuizReady).attemptId, 'att-2');
      await bloc.close();
    });

    test(
      'should show saved result when retry after timeout gets 409',
      () async {
        // Lần 1 timeout (server đã lưu), lần 2 nộp lại cùng attempt → 409
        var calls = 0;
        when(() => repo.submitQuiz('quiz', 'att-1', any())).thenAnswer((
          _,
        ) async {
          calls++;
          return calls == 1
              ? const Result.failure(NetworkFailure.timeout())
              : const Result.failure(
                  ServerFailure(statusCode: 409, code: 'CONFLICT'),
                );
        });
        when(() => repo.getQuizProgress('quiz')).thenAnswer(
          (_) async => Result.success(
            QuizProgress(
              quizId: 'quiz',
              isVerified: true,
              attempts: [
                QuizAttemptSummary(
                  id: 'att-1',
                  mode: QuizAttemptMode.official,
                  percentage: 50,
                  isPassed: false,
                  completedAt: DateTime.utc(2026, 11, 30),
                  timeSpentSeconds: 42,
                ),
              ],
            ),
          ),
        );
        when(
          () => repo.getQuizAttemptReview('quiz', 'att-1', any()),
        ).thenAnswer((_) async => const Result.success([]));
        final bloc = await ready();
        bloc
          ..add(const QuizAnswerSelected(0, 1))
          ..add(const QuizSubmitted());
        await _tick();
        expect((bloc.state as QuizReady).submitFailure, isA<NetworkFailure>());

        bloc.add(const QuizSubmitted());
        await _tick();

        expect(
          bloc.state,
          isA<QuizCompleted>()
              .having((s) => s.attemptId, 'attemptId', 'att-1')
              .having((s) => s.score, 'score', 50)
              .having((s) => s.timeSpentSeconds, 'time', 42),
        );
        verify(() => repo.startQuiz('quiz')).called(1);
        await bloc.close();
      },
    );

    test(
      'should keep answers so the student can retry after submit fails',
      () async {
        when(
          () => repo.submitQuiz('quiz', 'att-1', any()),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        final bloc = await ready();
        bloc
          ..add(const QuizAnswerSelected(0, 1))
          ..add(const QuizSubmitted());
        await _tick();

        // Kỳ vọng: còn answers/attempt để nộp lại, không bắt làm lượt mới
        expect(bloc.state, isA<QuizReady>());
        final s = bloc.state as QuizReady;
        expect(s.answers[0], {1});
        expect(s.attemptId, 'att-1');
        expect(s.submitFailure, const NetworkFailure());

        // Nộp lại dùng cùng attempt, không start lượt mới
        when(
          () => repo.submitQuiz('quiz', 'att-1', any()),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        bloc.add(const QuizSubmitted());
        await _tick();
        verify(() => repo.submitQuiz('quiz', 'att-1', any())).called(2);
        verify(() => repo.startQuiz('quiz')).called(1);
        await bloc.close();
      },
    );
  });
}
