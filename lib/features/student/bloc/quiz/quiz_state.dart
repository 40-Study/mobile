import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/models.dart';

sealed class QuizState extends Equatable {
  const QuizState();

  @override
  List<Object?> get props => [];
}

final class QuizInitial extends QuizState {
  const QuizInitial();
}

final class QuizLoading extends QuizState {
  const QuizLoading();
}

final class QuizReady extends QuizState {
  const QuizReady({
    required this.quizId,
    required this.attemptId,
    required this.questions,
    required this.currentIndex,
    required this.answers,
    required this.timeLimitMinutes,
    this.flaggedQuestions = const {},
    this.submitFailure,
    this.elapsedSeconds = 0,
  });

  final String quizId;
  final String attemptId;
  final List<QuizQuestionModel> questions;
  final int currentIndex;
  final Map<int, Set<int>> answers;
  final int timeLimitMinutes;
  final Set<int> flaggedQuestions;

  /// Lỗi nộp bài gần nhất; giữ nguyên bài làm để học sinh nộp lại cùng lượt
  final Failure? submitFailure;

  /// Số giây đã trôi qua của lượt làm tiếp (timer đếm phần còn lại)
  final int elapsedSeconds;

  QuizQuestionModel get currentQuestion => questions[currentIndex];
  Set<int> get currentAnswers => answers[currentIndex] ?? const {};
  int? get currentAnswer => currentAnswers.firstOrNull;
  bool isAnswerSelected(int questionIndex, int answerIndex) =>
      answers[questionIndex]?.contains(answerIndex) ?? false;
  bool get isFirstQuestion => currentIndex == 0;
  bool get isLastQuestion => currentIndex == questions.length - 1;
  int get answeredCount => answers.values.where((s) => s.isNotEmpty).length;
  double get progress =>
      questions.isEmpty ? 0 : answeredCount / questions.length;
  bool isQuestionFlagged(int index) => flaggedQuestions.contains(index);

  /// Mọi thay đổi khác xoá [submitFailure] trừ khi truyền lại
  QuizReady copyWith({
    int? currentIndex,
    Map<int, Set<int>>? answers,
    Set<int>? flaggedQuestions,
    Failure? submitFailure,
  }) {
    return QuizReady(
      quizId: quizId,
      attemptId: attemptId,
      questions: questions,
      currentIndex: currentIndex ?? this.currentIndex,
      answers: answers ?? this.answers,
      timeLimitMinutes: timeLimitMinutes,
      flaggedQuestions: flaggedQuestions ?? this.flaggedQuestions,
      submitFailure: submitFailure,
      elapsedSeconds: elapsedSeconds,
    );
  }

  @override
  List<Object?> get props => [
    quizId,
    attemptId,
    questions,
    currentIndex,
    answers,
    timeLimitMinutes,
    flaggedQuestions,
    submitFailure,
    elapsedSeconds,
  ];
}

final class QuizSubmitting extends QuizState {
  const QuizSubmitting();
}

final class QuizCompleted extends QuizState {
  const QuizCompleted({
    required this.correctCount,
    this.attemptId,
    required this.totalCount,
    required this.score,
    required this.timeLimitMinutes,
    this.timeSpentSeconds = 0,
    this.questions = const [],
    this.userAnswers = const {},
    this.reviewItems = const [],
  });

  final int correctCount;
  final String? attemptId;
  final int totalCount;
  final double score;
  final int timeLimitMinutes;
  final int timeSpentSeconds;
  final List<QuizQuestionModel> questions;
  final Map<int, Set<int>> userAnswers;
  final List<QuizReviewItemModel> reviewItems;

  @override
  List<Object?> get props => [
    correctCount,
    attemptId,
    totalCount,
    score,
    timeLimitMinutes,
    timeSpentSeconds,
    questions,
    userAnswers,
    reviewItems,
  ];
}

final class QuizFailure extends QuizState {
  const QuizFailure(
    this.failure, {
    this.submissionFailed = false,
    this.retryable = false,
  });

  final Failure failure;
  final bool submissionFailed;

  /// Lỗi tạm thời khi mở lại lượt dở → UI cho thử lại cùng lượt
  final bool retryable;

  @override
  List<Object?> get props => [failure, submissionFailed, retryable];
}
