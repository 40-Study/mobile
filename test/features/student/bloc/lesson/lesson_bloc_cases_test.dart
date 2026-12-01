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

class _Repo extends Mock implements StudentRepository {}

// UUID-like để không rơi vào nhánh mock preview
const _idA = '7f1c2a9e-0000-4000-8000-00000000000a';
const _idB = '7f1c2a9e-0000-4000-8000-00000000000b';
const _lessonA = LessonModel(id: _idA, title: 'Bài A');
const _lessonB = LessonModel(id: _idB, title: 'Bài B');

void _stubComplete(
  _Repo repo,
  Future<ApiResult<LessonCompletionResult>> Function() answer,
) {
  when(
    () => repo.markLessonComplete(
      any(),
      playedRanges: any(named: 'playedRanges'),
      durationSeconds: any(named: 'durationSeconds'),
    ),
  ).thenAnswer((_) => answer());
}

void main() {
  group('LessonBloc', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      when(
        () => repo.getQuizzesByLesson(any()),
      ).thenAnswer((_) async => const Result.success(<QuizModel>[]));
      when(() => repo.getCachedQuizProgress(any())).thenAnswer((_) async => null);
    });

    test('should drop an older lesson response after a newer start', () async {
      final slowA = Completer<ApiResult<LessonModel>>();
      when(() => repo.getLessonDetail(_idA)).thenAnswer((_) => slowA.future);
      when(
        () => repo.getLessonDetail(_idB),
      ).thenAnswer((_) async => const Result.success(_lessonB));
      final bloc = LessonBloc(repo)
        ..add(const LessonStarted(_idA))
        ..add(const LessonStarted(_idB));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      slowA.complete(const Result.success(_lessonA));
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final state = bloc.state as LessonSuccess;
      expect(state.lesson.id, _idB);
      await bloc.close();
    });

    blocTest<LessonBloc, LessonState>(
      'should change selected tab only when lesson is loaded',
      build: () {
        when(
          () => repo.getLessonDetail(_idA),
        ).thenAnswer((_) async => const Result.success(_lessonA));
        return LessonBloc(repo);
      },
      act: (b) async {
        b.add(const LessonContentTabChanged(LessonContentTab.notes));
        b.add(const LessonStarted(_idA));
        await Future<void>.delayed(Duration.zero);
        b.add(const LessonContentTabChanged(LessonContentTab.documents));
      },
      expect: () => [
        const LessonInProgress(),
        const LessonSuccess(lesson: _lessonA),
        const LessonSuccess(
          lesson: _lessonA,
          selectedTab: LessonContentTab.documents,
        ),
      ],
    );

    test('should not resend completion for an already completed lesson', () async {
      when(() => repo.getLessonDetail(_idA)).thenAnswer(
        (_) async => const Result.success(
          LessonModel(
            id: _idA,
            title: 'Bài A',
            progress: LessonProgressModel(status: 'completed'),
          ),
        ),
      );
      final bloc = LessonBloc(repo)..add(const LessonStarted(_idA));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const LessonCompleted());
      await Future<void>.delayed(Duration.zero);

      expect((bloc.state as LessonSuccess).isCompleted, isTrue);
      verifyNever(
        () => repo.markLessonComplete(
          any(),
          playedRanges: any(named: 'playedRanges'),
          durationSeconds: any(named: 'durationSeconds'),
        ),
      );
      await bloc.close();
    });

    test('should send one completion request when tapped twice', () async {
      when(
        () => repo.getLessonDetail(_idA),
      ).thenAnswer((_) async => const Result.success(_lessonA));
      final gate = Completer<ApiResult<LessonCompletionResult>>();
      _stubComplete(repo, () => gate.future);
      final bloc = LessonBloc(repo)..add(const LessonStarted(_idA));
      await Future<void>.delayed(Duration.zero);
      bloc
        ..add(const LessonCompleted())
        ..add(const LessonCompleted());
      await Future<void>.delayed(Duration.zero);
      gate.complete(
        const Result.success((lessonCompleted: true, courseCompleted: false)),
      );
      await Future<void>.delayed(Duration.zero);

      verify(
        () => repo.markLessonComplete(
          _idA,
          playedRanges: any(named: 'playedRanges'),
          durationSeconds: any(named: 'durationSeconds'),
        ),
      ).called(1);
      expect((bloc.state as LessonSuccess).isCompleted, isTrue);
      await bloc.close();
    });

    test('should forward played ranges and duration to the repository', () async {
      when(
        () => repo.getLessonDetail(_idA),
      ).thenAnswer((_) async => const Result.success(_lessonA));
      _stubComplete(
        repo,
        () async =>
            const Result.success((lessonCompleted: true, courseCompleted: true)),
      );
      final bloc = LessonBloc(repo)..add(const LessonStarted(_idA));
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        const LessonCompleted(
          playedRanges: [
            [0, 540],
          ],
          durationSeconds: 600,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      verify(
        () => repo.markLessonComplete(
          _idA,
          playedRanges: [
            [0, 540],
          ],
          durationSeconds: 600,
        ),
      ).called(1);
      final state = bloc.state as LessonSuccess;
      expect(state.courseCompleted, isTrue);
      expect(state.isCompleted, isTrue);
      await bloc.close();
    });

    test('should ignore a late completion response after session change', () async {
      when(
        () => repo.getLessonDetail(_idA),
      ).thenAnswer((_) async => const Result.success(_lessonA));
      final gate = Completer<ApiResult<LessonCompletionResult>>();
      _stubComplete(repo, () => gate.future);
      final bloc = LessonBloc(repo)..add(const LessonStarted(_idA));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const LessonCompleted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const LessonSessionChanged());
      await Future<void>.delayed(Duration.zero);
      gate.complete(
        const Result.success((lessonCompleted: true, courseCompleted: true)),
      );
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state, const LessonFailure(UnauthorizedFailure()));
      await bloc.close();
    });

    test('should end in session failure when attempts return 401', () async {
      when(
        () => repo.getLessonDetail(_idA),
      ).thenAnswer((_) async => const Result.success(_lessonA));
      when(() => repo.getQuizzesByLesson(_idA)).thenAnswer(
        (_) async => const Result.success([QuizModel(id: 'q1', title: 'Q1')]),
      );
      when(
        () => repo.getQuizProgress('q1'),
      ).thenAnswer((_) async => const Result.failure(UnauthorizedFailure()));
      final bloc = LessonBloc(repo)..add(const LessonStarted(_idA));
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(bloc.state, const LessonFailure(UnauthorizedFailure()));
      await bloc.close();
    });

    test('should request progress once per quiz for 30 quizzes', () async {
      final quizzes = [
        for (var i = 0; i < 30; i++) QuizModel(id: 'q$i', title: 'Quiz $i'),
      ];
      when(
        () => repo.getLessonDetail(_idA),
      ).thenAnswer((_) async => const Result.success(_lessonA));
      when(
        () => repo.getQuizzesByLesson(_idA),
      ).thenAnswer((_) async => Result.success(quizzes));
      when(() => repo.getQuizProgress(any())).thenAnswer(
        (inv) async => Result.success(
          QuizProgress(
            quizId: inv.positionalArguments.first as String,
            attempts: const [],
            isVerified: true,
          ),
        ),
      );
      final bloc = LessonBloc(repo)..add(const LessonStarted(_idA));
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final state = bloc.state as LessonSuccess;
      expect(state.quizProgress, hasLength(30));
      expect(state.quizProgressStatus, LessonQuizProgressStatus.success);
      expect(state.verifiedCompletedQuizCount, 0);
      verify(() => repo.getQuizProgress(any())).called(30);
      await bloc.close();
    });
  });

  group('LessonSuccess', () {
    LessonSuccess withContents(List<LessonContentModel> contents) =>
        LessonSuccess(
          lesson: LessonModel(id: _idA, title: 'A', contents: contents),
        );

    test('should prefer signed HLS url over raw video url', () {
      final state = withContents(const [
        LessonContentModel(
          id: 'v',
          type: 'video',
          title: 'Video',
          videoUrl: 'https://cdn.test/raw.mp4',
          videoHlsUrl: '/api/hls/v/index.m3u8',
        ),
      ]);
      expect(state.videoUrl, '/api/hls/v/index.m3u8');
    });

    test('should fall back to raw url and be null without video', () {
      expect(
        withContents(const [
          LessonContentModel(
            id: 'v',
            type: 'video',
            title: 'V',
            videoUrl: 'https://cdn.test/raw.mp4',
          ),
        ]).videoUrl,
        'https://cdn.test/raw.mp4',
      );
      expect(
        withContents(const [
          LessonContentModel(id: 'a', type: 'article', title: 'A'),
        ]).videoUrl,
        isNull,
      );
      expect(
        const LessonSuccess(lesson: _lessonA).videoUrl,
        isNull,
      );
    });
  });
}
