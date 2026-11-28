import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/config/preview_flags.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/data/mock/mock_course_detail_data.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/repository/student_repository.dart';

class LessonBloc extends Bloc<LessonEvent, LessonState> {
  LessonBloc(this._repository) : super(const LessonInitial()) {
    on<LessonStarted>(_onStarted);
    on<LessonSessionChanged>((event, emit) {
      ++_lessonVersion;
      ++_progressVersion;
      _lessonId = null;
      emit(const LessonFailure(UnauthorizedFailure()));
    });
    on<LessonContentTabChanged>(_onTabChanged);
    on<LessonCompleted>(_onCompleted);
    on<LessonQuizProgressRefreshed>(_onQuizProgressRefreshed);
  }

  final StudentRepository _repository;
  String? _lessonId;
  int _lessonVersion = 0;
  int _progressVersion = 0;

  Future<void> _onStarted(
    LessonStarted event,
    Emitter<LessonState> emit,
  ) async {
    final version = ++_lessonVersion;
    ++_progressVersion;
    _lessonId = event.lessonId;
    emit(const LessonInProgress());

    if (kPreviewDataEnabled &&
        MockCourseDetailData.isMockLessonId(event.lessonId)) {
      final mockLesson = MockCourseDetailData.getMockLesson(event.lessonId);
      emit(
        LessonSuccess(lesson: mockLesson, isCompleted: true, quizzes: const []),
      );
      return;
    }

    final result = await _repository.getLessonDetail(event.lessonId);

    if (version != _lessonVersion) return;
    await result.when(
      success: (lesson) async {
        final isCompleted = lesson.progress?.status == 'completed';
        // Fetch quizzes for this lesson
        final quizzesResult = await _repository.getQuizzesByLesson(
          event.lessonId,
        );
        if (version != _lessonVersion) return;
        final quizzes = quizzesResult.when(
          success: (q) => q,
          failure: (_) => <QuizModel>[],
        );
        emit(
          LessonSuccess(
            lesson: lesson,
            isCompleted: isCompleted,
            quizzes: quizzes,
            quizzesUnavailable: quizzesResult is FailureResult,
          ),
        );
        await _loadQuizProgress(emit);
      },
      failure: (error) {
        emit(LessonFailure(error));
      },
    );
  }

  Future<void> _onQuizProgressRefreshed(
    LessonQuizProgressRefreshed event,
    Emitter<LessonState> emit,
  ) async {
    if (!await _loadQuizProgress(emit)) return;
    final latest = state;
    if (!event.completeIfAllPassed || latest is! LessonSuccess) return;
    if (latest.isCompleted || latest.quizzes.isEmpty) return;
    if (latest.verifiedCompletedQuizCount == latest.quizzes.length) {
      add(const LessonCompleted());
    }
  }

  // Cache hiển thị trước cho nhanh, sau đó server là nguồn quyết định
  Future<bool> _loadQuizProgress(Emitter<LessonState> emit) async {
    final initial = state;
    if (initial is! LessonSuccess || initial.quizzes.isEmpty) return false;
    final version = ++_progressVersion;
    final quizzes = initial.quizzes;

    final fallback = <String, QuizProgress>{};
    for (final quiz in quizzes) {
      final known =
          initial.quizProgress[quiz.id] ??
          await _repository.getCachedQuizProgress(quiz.id);
      if (version != _progressVersion) return false;
      if (known != null) fallback[quiz.id] = known.asUnverified();
    }
    final beforeFetch = state;
    if (beforeFetch is! LessonSuccess) return false;
    emit(
      beforeFetch.copyWith(
        quizProgress: fallback,
        quizProgressStatus: LessonQuizProgressStatus.loading,
      ),
    );

    final results = await Future.wait(
      quizzes.map((quiz) => _repository.getQuizProgress(quiz.id)),
    );
    final latest = state;
    if (version != _progressVersion || latest is! LessonSuccess) return false;

    final merged = Map<String, QuizProgress>.of(fallback);
    var anyFailed = false;
    for (var i = 0; i < quizzes.length; i++) {
      switch (results[i]) {
        case Success(value: final progress):
          merged[quizzes[i].id] = progress;
        case FailureResult(error: UnauthorizedFailure()):
          emit(const LessonFailure(UnauthorizedFailure()));
          return false;
        case FailureResult():
          anyFailed = true;
      }
    }

    emit(
      latest.copyWith(
        quizProgress: merged,
        quizProgressStatus: anyFailed
            ? LessonQuizProgressStatus.failure
            : LessonQuizProgressStatus.success,
      ),
    );
    return !anyFailed;
  }

  void _onTabChanged(LessonContentTabChanged event, Emitter<LessonState> emit) {
    final currentState = state;
    if (currentState is LessonSuccess) {
      emit(currentState.copyWith(selectedTab: event.tab));
    }
  }

  Future<void> _onCompleted(
    LessonCompleted event,
    Emitter<LessonState> emit,
  ) async {
    final currentState = state;
    // Đã completed thì không gửi lại
    if (currentState is! LessonSuccess || _lessonId == null) return;
    if (currentState.isCompleted ||
        currentState.isCompleting ||
        currentState.quizzesUnavailable) {
      return;
    }
    final version = _lessonVersion;
    emit(currentState.copyWith(isCompleting: true));

    final result = await _repository.markLessonComplete(
      _lessonId!,
      playedRanges: event.playedRanges,
      durationSeconds: event.durationSeconds,
    );
    // Dùng state mới nhất: response cũ về muộn không được hạ trạng thái completed
    final latest = state;
    if (version != _lessonVersion || latest is! LessonSuccess) return;
    emit(
      result.when(
        success: (r) => latest.copyWith(
          isCompleting: false,
          isCompleted: latest.isCompleted || r.lessonCompleted,
          courseCompleted: latest.courseCompleted || r.courseCompleted,
        ),
        failure: (error) =>
            latest.copyWith(isCompleting: false, completionError: error),
      ),
    );
  }
}
