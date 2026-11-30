import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/quiz/quiz_event.dart';
import 'package:study/features/student/bloc/quiz/quiz_state.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/repository/student_repository.dart';

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  QuizBloc(this._repository) : super(const QuizInitial()) {
    on<QuizStarted>(_onStarted);
    on<QuizAnswerSelected>(_onAnswerSelected);
    on<QuizNextQuestion>(_onNextQuestion);
    on<QuizPreviousQuestion>(_onPreviousQuestion);
    on<QuizGoToQuestion>(_onGoToQuestion);
    on<QuizQuestionFlagToggled>(_onQuestionFlagToggled);
    on<QuizSubmitted>(_onSubmitted);
  }

  final StudentRepository _repository;
  int _requestVersion = 0;

  Future<void> _onStarted(QuizStarted event, Emitter<QuizState> emit) async {
    final version = ++_requestVersion;
    emit(const QuizLoading());

    final result = await _repository.startQuiz(event.quizId);
    if (version != _requestVersion) return;

    result.when(
      success: (data) {
        if (data.questions.isEmpty) {
          emit(const QuizFailure(ServerFailure(code: 'QUIZ_EMPTY')));
          return;
        }
        emit(
          QuizReady(
            quizId: event.quizId,
            attemptId: data.attemptId,
            questions: data.questions,
            currentIndex: 0,
            answers: const {},
            timeLimitMinutes: data.timeLimitMinutes,
          ),
        );
      },
      failure: (failure) {
        emit(QuizFailure(failure));
      },
    );
  }

  void _onAnswerSelected(QuizAnswerSelected event, Emitter<QuizState> emit) {
    final current = state;
    if (current is! QuizReady) return;
    if (event.questionIndex < 0 ||
        event.questionIndex >= current.questions.length) {
      return;
    }
    final question = current.questions[event.questionIndex];
    if (event.answerIndex < 0 || event.answerIndex >= question.answers.length) {
      return;
    }

    final newAnswers = Map<int, Set<int>>.from(
      current.answers.map((k, v) => MapEntry(k, Set<int>.from(v))),
    );

    final currentSet = newAnswers[event.questionIndex] ?? <int>{};
    if (question.isMultipleChoice) {
      // Toggle for multiple choice
      if (currentSet.contains(event.answerIndex)) {
        currentSet.remove(event.answerIndex);
      } else {
        currentSet.add(event.answerIndex);
      }
      if (currentSet.isEmpty) {
        newAnswers.remove(event.questionIndex);
      } else {
        newAnswers[event.questionIndex] = currentSet;
      }
    } else {
      // Single choice / true_false: replace with single answer
      newAnswers[event.questionIndex] = {event.answerIndex};
    }

    emit(current.copyWith(answers: newAnswers));
  }

  void _onNextQuestion(QuizNextQuestion event, Emitter<QuizState> emit) {
    final current = state;
    if (current is! QuizReady) return;
    if (current.isLastQuestion) return;

    emit(current.copyWith(currentIndex: current.currentIndex + 1));
  }

  void _onPreviousQuestion(
    QuizPreviousQuestion event,
    Emitter<QuizState> emit,
  ) {
    final current = state;
    if (current is! QuizReady) return;
    if (current.isFirstQuestion) return;

    emit(current.copyWith(currentIndex: current.currentIndex - 1));
  }

  void _onGoToQuestion(QuizGoToQuestion event, Emitter<QuizState> emit) {
    final current = state;
    if (current is! QuizReady) return;
    if (event.index < 0 || event.index >= current.questions.length) return;

    emit(current.copyWith(currentIndex: event.index));
  }

  void _onQuestionFlagToggled(
    QuizQuestionFlagToggled event,
    Emitter<QuizState> emit,
  ) {
    final current = state;
    if (current is! QuizReady) return;
    if (event.questionIndex < 0 ||
        event.questionIndex >= current.questions.length) {
      return;
    }

    final newFlags = Set<int>.from(current.flaggedQuestions);
    if (newFlags.contains(event.questionIndex)) {
      newFlags.remove(event.questionIndex);
    } else {
      newFlags.add(event.questionIndex);
    }

    emit(current.copyWith(flaggedQuestions: newFlags));
  }

  Future<void> _onSubmitted(
    QuizSubmitted event,
    Emitter<QuizState> emit,
  ) async {
    final current = state;
    if (current is! QuizReady) return;

    final version = ++_requestVersion;
    emit(const QuizSubmitting());

    // Convert answers: questionIndex -> Set<answerIndex> to [{question_id, selected_answer_ids}]
    final apiAnswers = <Map<String, dynamic>>[];
    for (final entry in current.answers.entries) {
      final questionIndex = entry.key;
      final selectedIndices = entry.value;
      if (selectedIndices.isEmpty) continue;
      final question = current.questions[questionIndex];
      final selectedIds = <String>[];
      for (final idx in selectedIndices) {
        if (idx < question.answers.length) {
          selectedIds.add(question.answers[idx].id);
        }
      }
      if (selectedIds.isNotEmpty) {
        apiAnswers.add({
          'question_id': question.id,
          'selected_answer_ids': selectedIds,
        });
      }
    }

    final result = await _repository.submitQuiz(
      current.quizId,
      current.attemptId,
      apiAnswers,
    );

    if (version != _requestVersion) return;
    switch (result) {
      case Success(value: final submitResult):
        await _emitCompleted(
          emit,
          current,
          version,
          score: submitResult.percentage,
          timeSpentSeconds: submitResult.timeSpentSeconds,
        );

      case FailureResult(error: final error):
        // 409: server đã lưu lượt này (vd lần trước timeout sau khi lưu)
        // → lấy kết quả của chính attempt đó, không tạo lượt mới
        if (error is ServerFailure && error.statusCode == 409) {
          await _recoverSubmitted(emit, current, version, error);
          return;
        }
        // 403/404: lượt làm/quyền đã mất, nộp lại vô ích → màn lỗi
        if (error is ServerFailure &&
            (error.statusCode == 403 || error.statusCode == 404)) {
          emit(QuizFailure(error, submissionFailed: true));
          return;
        }
        // Lỗi tạm thời: giữ bài làm + attemptId để nộp lại cùng lượt
        emit(current.copyWith(submitFailure: error));
    }
  }

  Future<void> _recoverSubmitted(
    Emitter<QuizState> emit,
    QuizReady current,
    int version,
    Failure error,
  ) async {
    final progress = await _repository.getQuizProgress(current.quizId);
    if (version != _requestVersion) return;
    final attempt = progress.valueOrNull?.attempts
        .where((a) => a.id == current.attemptId)
        .firstOrNull;
    if (attempt == null) {
      // Chưa xác nhận được kết quả: giữ bài để thử lại
      emit(current.copyWith(submitFailure: error));
      return;
    }
    await _emitCompleted(
      emit,
      current,
      version,
      score: attempt.percentage,
      timeSpentSeconds: attempt.timeSpentSeconds,
    );
  }

  Future<void> _emitCompleted(
    Emitter<QuizState> emit,
    QuizReady current,
    int version, {
    required double score,
    required int timeSpentSeconds,
  }) async {
    var reviewItems = const <QuizReviewItemModel>[];
    try {
      final reviewResult = await _repository.getQuizAttemptReview(
        current.quizId,
        current.attemptId,
        current.questions,
      );
      if (version != _requestVersion) return;
      switch (reviewResult) {
        case Success(value: final items):
          reviewItems = items;
        case FailureResult():
          break;
      }
    } catch (_) {
      // Fallback if review endpoint fails or is unmocked in tests
    }

    if (version != _requestVersion) return;
    final int totalCount;
    final int correctCount;
    if (reviewItems.isNotEmpty) {
      totalCount = reviewItems.length;
      correctCount = reviewItems.where((e) => e.isCorrect).length;
    } else {
      totalCount = current.questions.length;
      correctCount = (score * totalCount / 100).round();
    }

    // Không ghi kết quả local: màn gọi refresh attempt từ server sau khi pop
    emit(
      QuizCompleted(
        correctCount: correctCount,
        attemptId: current.attemptId,
        totalCount: totalCount,
        score: score,
        timeLimitMinutes: current.timeLimitMinutes,
        timeSpentSeconds: timeSpentSeconds,
        questions: current.questions,
        userAnswers: current.answers,
        reviewItems: reviewItems,
      ),
    );
  }
}
