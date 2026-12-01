import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_event.dart';
import 'package:study/features/student/bloc/quiz/quiz_state.dart';
import 'package:study/features/student/data/models/quiz_attempt_draft.dart';
import 'package:study/features/student/data/models/quiz_question_model.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Repo extends Mock implements StudentRepository {}

const _questions = [
  QuizQuestionModel(
    id: 'q1',
    answers: [
      QuizAnswerModel(id: 'a1'),
      QuizAnswerModel(id: 'a2'),
    ],
  ),
  QuizQuestionModel(
    id: 'q2',
    questionType: 'multiple_choice',
    answers: [
      QuizAnswerModel(id: 'b1'),
      QuizAnswerModel(id: 'b2'),
      QuizAnswerModel(id: 'b3'),
    ],
  ),
  QuizQuestionModel(
    id: 'q3',
    answers: [QuizAnswerModel(id: 'c1')],
  ),
];

const _locked = ServerFailure(code: quizLockedByContestCode, statusCode: 403);

final _now = DateTime.utc(2026, 12, 1, 10);

void main() {
  setUpAll(() {
    registerFallbackValue(const QuizSavedAnswer(questionId: 'x'));
  });

  group('QuizBloc draft', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      when(
        () => repo.saveQuizAnswer(any(), any()),
      ).thenAnswer((_) async => const Result.success(null));
      when(() => repo.forgetActiveQuiz(any())).thenAnswer((_) async {});
    });

    QuizBloc build() => QuizBloc(repo, clock: () => _now);

    blocTest<QuizBloc, QuizState>(
      'should resume saved answers and remaining time without new attempt',
      build: () {
        when(() => repo.resumeQuiz('quiz')).thenAnswer(
          (_) async => Result.success(
            QuizResumeData(
              attemptId: 'att-1',
              questions: _questions,
              timeLimitMinutes: 10,
              startedAt: _now.subtract(const Duration(minutes: 3)),
              savedAnswers: const [
                QuizSavedAnswer(questionId: 'q1', selectedAnswerIds: ['a2']),
                QuizSavedAnswer(
                  questionId: 'q2',
                  selectedAnswerIds: ['b1', 'b3'],
                ),
                // Id lạ / câu không còn trong đề → bỏ qua
                QuizSavedAnswer(questionId: 'q3', selectedAnswerIds: ['zz']),
                QuizSavedAnswer(questionId: 'gone', selectedAnswerIds: ['a1']),
              ],
            ),
          ),
        );
        return build();
      },
      act: (bloc) => bloc.add(const QuizStarted('quiz')),
      expect: () => [
        const QuizLoading(),
        isA<QuizReady>()
            .having((s) => s.attemptId, 'attemptId', 'att-1')
            .having((s) => s.answers, 'answers', {
              0: {1},
              1: {0, 2},
            })
            .having((s) => s.elapsedSeconds, 'elapsed', 180),
      ],
      verify: (_) => verifyNever(() => repo.startQuiz(any())),
    );

    blocTest<QuizBloc, QuizState>(
      'should start a new attempt when there is no draft to resume',
      build: () {
        when(
          () => repo.resumeQuiz('quiz'),
        ).thenAnswer((_) async => const Result.success(null));
        when(() => repo.startQuiz('quiz')).thenAnswer(
          (_) async => const Result.success((
            attemptId: 'new',
            questions: _questions,
            timeLimitMinutes: 5,
          )),
        );
        return build();
      },
      act: (bloc) => bloc.add(const QuizStarted('quiz')),
      expect: () => [
        const QuizLoading(),
        isA<QuizReady>()
            .having((s) => s.attemptId, 'attemptId', 'new')
            .having((s) => s.answers, 'answers', isEmpty)
            .having((s) => s.elapsedSeconds, 'elapsed', 0),
      ],
    );

    blocTest<QuizBloc, QuizState>(
      'should offer retry without new attempt when resume fails transiently',
      build: () {
        when(() => repo.resumeQuiz('quiz')).thenAnswer(
          (_) async => const Result.failure(ServerFailure(statusCode: 500)),
        );
        return build();
      },
      act: (bloc) => bloc.add(const QuizStarted('quiz')),
      expect: () => [
        const QuizLoading(),
        const QuizFailure(ServerFailure(statusCode: 500), retryable: true),
      ],
      verify: (_) {
        // Không tốn lượt mới, không xoá lượt đang nhớ
        verifyNever(() => repo.startQuiz(any()));
        verifyNever(() => repo.forgetActiveQuiz(any()));
      },
    );

    blocTest<QuizBloc, QuizState>(
      'should resume the same attempt when retry succeeds',
      build: () {
        var calls = 0;
        when(() => repo.resumeQuiz('quiz')).thenAnswer(
          (_) async => ++calls == 1
              ? const Result.failure(NetworkFailure())
              : Result.success(
                  QuizResumeData(
                    attemptId: 'att-1',
                    questions: _questions,
                    timeLimitMinutes: 10,
                    startedAt: _now,
                    savedAnswers: const [],
                  ),
                ),
        );
        return build();
      },
      act: (bloc) async {
        bloc.add(const QuizStarted('quiz'));
        await bloc.stream.firstWhere((s) => s is QuizFailure);
        bloc.add(const QuizStarted('quiz'));
      },
      expect: () => [
        const QuizLoading(),
        const QuizFailure(NetworkFailure(), retryable: true),
        const QuizLoading(),
        isA<QuizReady>().having((s) => s.attemptId, 'attemptId', 'att-1'),
      ],
      verify: (_) => verifyNever(() => repo.startQuiz(any())),
    );

    blocTest<QuizBloc, QuizState>(
      'should show contest lock from progress without starting',
      build: () {
        when(
          () => repo.resumeQuiz('quiz'),
        ).thenAnswer((_) async => const Result.failure(_locked));
        return build();
      },
      act: (bloc) => bloc.add(const QuizStarted('quiz')),
      expect: () => [const QuizLoading(), const QuizFailure(_locked)],
      verify: (_) => verifyNever(() => repo.startQuiz(any())),
    );

    test('should keep answers chosen in session over server draft', () {
      final restored = QuizBloc.restoreDraftAnswers(
        _questions,
        const [
          QuizSavedAnswer(questionId: 'q1', selectedAnswerIds: ['a1']),
          QuizSavedAnswer(questionId: 'q3', selectedAnswerIds: ['c1']),
        ],
        current: const {
          0: {1},
        },
      );
      expect(restored, {
        0: {1},
        2: {0},
      });
    });

    test('should keep only one answer for single choice draft', () {
      final restored = QuizBloc.restoreDraftAnswers(_questions, const [
        QuizSavedAnswer(questionId: 'q1', selectedAnswerIds: ['a1', 'a2']),
      ]);
      expect(restored, {
        0: {0},
      });
    });

    blocTest<QuizBloc, QuizState>(
      'should save the full selection of a question as draft',
      build: () {
        when(
          () => repo.resumeQuiz('quiz'),
        ).thenAnswer((_) async => const Result.success(null));
        when(() => repo.startQuiz('quiz')).thenAnswer(
          (_) async => const Result.success((
            attemptId: 'att',
            questions: _questions,
            timeLimitMinutes: 5,
          )),
        );
        return build();
      },
      act: (bloc) async {
        bloc.add(const QuizStarted('quiz'));
        await bloc.stream.firstWhere((s) => s is QuizReady);
        bloc
          ..add(const QuizAnswerSelected(1, 2))
          ..add(const QuizAnswerSelected(1, 0));
        await Future<void>.delayed(Duration.zero);
      },
      skip: 2,
      verify: (_) {
        final calls = verify(
          () => repo.saveQuizAnswer('att', captureAny()),
        ).captured;
        expect(calls, const [
          QuizSavedAnswer(questionId: 'q2', selectedAnswerIds: ['b3']),
          QuizSavedAnswer(questionId: 'q2', selectedAnswerIds: ['b1', 'b3']),
        ]);
      },
    );

    blocTest<QuizBloc, QuizState>(
      'should stop saving and show lock once when save-answer is locked',
      build: () {
        when(
          () => repo.resumeQuiz('quiz'),
        ).thenAnswer((_) async => const Result.success(null));
        when(() => repo.startQuiz('quiz')).thenAnswer(
          (_) async => const Result.success((
            attemptId: 'att',
            questions: _questions,
            timeLimitMinutes: 5,
          )),
        );
        when(
          () => repo.saveQuizAnswer(any(), any()),
        ).thenAnswer((_) async => const Result.failure(_locked));
        return build();
      },
      act: (bloc) async {
        bloc.add(const QuizStarted('quiz'));
        await bloc.stream.firstWhere((s) => s is QuizReady);
        bloc
          ..add(const QuizAnswerSelected(0, 0))
          ..add(const QuizAnswerSelected(0, 1));
        await bloc.stream.firstWhere((s) => s is QuizFailure);
      },
      skip: 4,
      expect: () => [const QuizFailure(_locked)],
      verify: (_) {
        // Không retry: chỉ một request lưu nháp
        verify(() => repo.saveQuizAnswer(any(), any())).called(1);
        verify(() => repo.forgetActiveQuiz('quiz')).called(1);
      },
    );
  });
}
