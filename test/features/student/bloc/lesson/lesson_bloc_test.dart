import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _StudentRepository extends Mock implements StudentRepository {}

// UUID để không rơi vào nhánh mock khi preview bật
const _lessonId = '7f1c2a9e-0000-4000-8000-000000000001';
const _lesson = LessonModel(id: _lessonId, title: 'Bài 1');

void main() {
  group('LessonBloc', () {
    late _StudentRepository repo;

    setUp(() {
      repo = _StudentRepository();
      when(() => repo.getQuizzesByLesson(_lessonId))
          .thenAnswer((_) async => const Result.success(<QuizModel>[]));
    });

    blocTest<LessonBloc, LessonState>(
      'should emit LessonFailure when getLessonDetail fails',
      build: () {
        when(() => repo.getLessonDetail(_lessonId)).thenAnswer(
          (_) async => const Result.failure(ServerFailure(message: 'boom')),
        );
        return LessonBloc(repo);
      },
      act: (b) => b.add(const LessonStarted(_lessonId)),
      expect: () => [
        const LessonInProgress(),
        const LessonFailure(ServerFailure(message: 'boom')),
      ],
    );

    blocTest<LessonBloc, LessonState>(
      'should keep isCompleted false and set completionError when markLessonComplete fails',
      build: () {
        when(() => repo.getLessonDetail(_lessonId))
            .thenAnswer((_) async => const Result.success(_lesson));
        when(
          () => repo.markLessonComplete(
            _lessonId,
            playedRanges: any(named: 'playedRanges'),
            durationSeconds: any(named: 'durationSeconds'),
          ),
        ).thenAnswer(
          (_) async => const Result.failure(ServerFailure(message: 'denied')),
        );
        return LessonBloc(repo);
      },
      act: (b) async {
        b.add(const LessonStarted(_lessonId));
        await Future<void>.delayed(Duration.zero);
        b.add(const LessonCompleted());
      },
      expect: () => [
        const LessonInProgress(),
        const LessonSuccess(lesson: _lesson),
        const LessonSuccess(lesson: _lesson, isCompleting: true),
        const LessonSuccess(
          lesson: _lesson,
          completionError: ServerFailure(message: 'denied'),
        ),
      ],
    );

    blocTest<LessonBloc, LessonState>(
      'should set isCompleted true when markLessonComplete succeeds',
      build: () {
        when(() => repo.getLessonDetail(_lessonId))
            .thenAnswer((_) async => const Result.success(_lesson));
        when(
          () => repo.markLessonComplete(
            _lessonId,
            playedRanges: any(named: 'playedRanges'),
            durationSeconds: any(named: 'durationSeconds'),
          ),
        ).thenAnswer(
          (_) async => const Result.success((
            lessonCompleted: true,
            courseCompleted: false,
          )),
        );
        return LessonBloc(repo);
      },
      act: (b) async {
        b.add(const LessonStarted(_lessonId));
        await Future<void>.delayed(Duration.zero);
        b.add(const LessonCompleted());
      },
      skip: 2,
      expect: () => [
        const LessonSuccess(lesson: _lesson, isCompleting: true),
        const LessonSuccess(lesson: _lesson, isCompleted: true),
      ],
    );

    blocTest<LessonBloc, LessonState>(
      'should keep isCompleted false when server has not completed the lesson',
      build: () {
        when(() => repo.getLessonDetail(_lessonId))
            .thenAnswer((_) async => const Result.success(_lesson));
        when(
          () => repo.markLessonComplete(
            _lessonId,
            playedRanges: any(named: 'playedRanges'),
            durationSeconds: any(named: 'durationSeconds'),
          ),
        ).thenAnswer(
          (_) async => const Result.success((
            lessonCompleted: false,
            courseCompleted: false,
          )),
        );
        return LessonBloc(repo);
      },
      act: (b) async {
        b.add(const LessonStarted(_lessonId));
        await Future<void>.delayed(Duration.zero);
        b.add(const LessonCompleted());
      },
      skip: 2,
      expect: () => [
        const LessonSuccess(lesson: _lesson, isCompleting: true),
        const LessonSuccess(lesson: _lesson),
      ],
    );

    group('quiz progress', () {
      const quiz = QuizModel(id: 'quiz-1', title: 'Quiz 1');
      final passed = QuizProgress(
        quizId: 'quiz-1',
        isVerified: true,
        attempts: [
          QuizAttemptSummary(
            id: 'att-1',
            mode: QuizAttemptMode.official,
            percentage: 90,
            isPassed: true,
            completedAt: DateTime.utc(2026, 11, 20),
          ),
        ],
      );
      final practiceOnly = QuizProgress(
        quizId: 'quiz-1',
        isVerified: true,
        attempts: [
          QuizAttemptSummary(
            id: 'att-p',
            mode: QuizAttemptMode.practice,
            percentage: 100,
            isPassed: true,
            completedAt: DateTime.utc(2026, 11, 20),
          ),
        ],
      );
      final empty = QuizProgress(
        quizId: 'quiz-1',
        isVerified: true,
        attempts: const [],
      );

      setUp(() {
        when(() => repo.getLessonDetail(_lessonId))
            .thenAnswer((_) async => const Result.success(_lesson));
        when(() => repo.getQuizzesByLesson(_lessonId))
            .thenAnswer((_) async => const Result.success([quiz]));
        when(() => repo.getCachedQuizProgress('quiz-1'))
            .thenAnswer((_) async => null);
        when(
          () => repo.markLessonComplete(
            _lessonId,
            playedRanges: any(named: 'playedRanges'),
            durationSeconds: any(named: 'durationSeconds'),
          ),
        ).thenAnswer(
          (_) async => const Result.success((
            lessonCompleted: true,
            courseCompleted: false,
          )),
        );
      });

      blocTest<LessonBloc, LessonState>(
        'should refresh from server after submit and complete the lesson',
        build: () {
          var call = 0;
          when(() => repo.getQuizProgress('quiz-1')).thenAnswer(
            (_) async => Result.success(call++ == 0 ? empty : passed),
          );
          return LessonBloc(repo);
        },
        act: (b) async {
          b.add(const LessonStarted(_lessonId));
          await b.stream.firstWhere(
            (s) =>
                s is LessonSuccess &&
                s.quizProgressStatus == LessonQuizProgressStatus.success,
          );
          b.add(const LessonQuizProgressRefreshed(completeIfAllPassed: true));
          await b.stream
              .firstWhere((s) => s is LessonSuccess && s.isCompleted)
              .timeout(const Duration(seconds: 2));
        },
        verify: (b) {
          final s = b.state as LessonSuccess;
          expect(s.verifiedCompletedQuizCount, 1);
          verify(() => repo.getQuizProgress('quiz-1')).called(2);
          verify(
            () => repo.markLessonComplete(
              _lessonId,
              playedRanges: any(named: 'playedRanges'),
              durationSeconds: any(named: 'durationSeconds'),
            ),
          ).called(1);
        },
      );

      blocTest<LessonBloc, LessonState>(
        'should not count a practice pass as completion',
        build: () {
          when(() => repo.getQuizProgress('quiz-1'))
              .thenAnswer((_) async => Result.success(practiceOnly));
          return LessonBloc(repo);
        },
        act: (b) async {
          b.add(const LessonStarted(_lessonId));
          await b.stream.firstWhere(
            (s) =>
                s is LessonSuccess &&
                s.quizProgressStatus == LessonQuizProgressStatus.success,
          );
          b.add(const LessonQuizProgressRefreshed(completeIfAllPassed: true));
          await Future<void>.delayed(Duration.zero);
        },
        verify: (b) {
          final s = b.state as LessonSuccess;
          expect(s.quizProgress['quiz-1']?.hasSubmitted, isTrue);
          expect(s.verifiedCompletedQuizCount, 0);
          verifyNever(
            () => repo.markLessonComplete(
              _lessonId,
              playedRanges: any(named: 'playedRanges'),
              durationSeconds: any(named: 'durationSeconds'),
            ),
          );
        },
      );

      blocTest<LessonBloc, LessonState>(
        'should keep cached pass unverified when the network fails',
        build: () {
          when(() => repo.getCachedQuizProgress('quiz-1'))
              .thenAnswer((_) async => passed.asUnverified());
          when(() => repo.getQuizProgress('quiz-1'))
              .thenAnswer((_) async => const Result.failure(NetworkFailure()));
          return LessonBloc(repo);
        },
        act: (b) async {
          b.add(const LessonStarted(_lessonId));
          await b.stream.firstWhere(
            (s) =>
                s is LessonSuccess &&
                s.quizProgressStatus == LessonQuizProgressStatus.failure,
          );
          b.add(const LessonQuizProgressRefreshed(completeIfAllPassed: true));
          await Future<void>.delayed(Duration.zero);
        },
        verify: (b) {
          final s = b.state as LessonSuccess;
          expect(s.quizProgressStatus, LessonQuizProgressStatus.failure);
          expect(s.quizProgress['quiz-1']?.isVerified, isFalse);
          expect(s.quizProgress['quiz-1']?.hasSubmitted, isTrue);
          expect(s.verifiedCompletedQuizCount, 0);
          verifyNever(
            () => repo.markLessonComplete(
              _lessonId,
              playedRanges: any(named: 'playedRanges'),
              durationSeconds: any(named: 'durationSeconds'),
            ),
          );
        },
      );

      test(
        'should discard an older attempt response after a newer refresh',
        () async {
          final older = Completer<ApiResult<QuizProgress>>();
          final newer = Completer<ApiResult<QuizProgress>>();
          final started = [Completer<void>(), Completer<void>()];
          var request = 0;
          when(() => repo.getLessonDetail(_lessonId))
              .thenAnswer((_) async => const Result.success(_lesson));
          when(() => repo.getQuizzesByLesson(_lessonId))
              .thenAnswer((_) async => const Result.success([quiz]));
          when(() => repo.getCachedQuizProgress(quiz.id))
              .thenAnswer((_) async => null);
          when(() => repo.getQuizProgress(quiz.id)).thenAnswer((_) {
            final index = request++;
            started[index].complete();
            return [older.future, newer.future][index];
          });
          final bloc = LessonBloc(repo);
          addTearDown(bloc.close);
          bloc.add(const LessonStarted(_lessonId));
          await started[0].future;
          bloc.add(const LessonQuizProgressRefreshed());
          await started[1].future;
          newer.complete(Result.success(passed));
          await Future<void>.delayed(Duration.zero);
          older.complete(
            Result.success(
              QuizProgress(quizId: quiz.id, attempts: [], isVerified: true),
            ),
          );
          await Future<void>.delayed(Duration.zero);
          expect((bloc.state as LessonSuccess).quizProgress[quiz.id], passed);
        },
      );

      blocTest<LessonBloc, LessonState>(
        'should block completion while the quiz list is unavailable',
        build: () {
          when(() => repo.getQuizzesByLesson(_lessonId))
              .thenAnswer((_) async => const Result.failure(NetworkFailure()));
          return LessonBloc(repo);
        },
        act: (b) async {
          b.add(const LessonStarted(_lessonId));
          await b.stream.firstWhere((state) => state is LessonSuccess);
          b.add(const LessonCompleted());
        },
        verify: (_) => verifyNever(
          () => repo.markLessonComplete(
            _lessonId,
            playedRanges: any(named: 'playedRanges'),
            durationSeconds: any(named: 'durationSeconds'),
          ),
        ),
        expect: () => [
          const LessonInProgress(),
          const LessonSuccess(lesson: _lesson, quizzesUnavailable: true),
        ],
      );
    });
  });
}
