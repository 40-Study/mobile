import 'package:equatable/equatable.dart';
import 'package:study/features/student/data/models/quiz_question_model.dart';

/// 403 khi quiz đang gắn cuộc thi (start / progress / save-answer / submit).
const quizLockedByContestCode = 'QUIZ_LOCKED_BY_CONTEST';

/// Một câu đã lưu nháp (`POST /attempts/:id/save-answer`, `saved_answers[]`).
class QuizSavedAnswer extends Equatable {
  const QuizSavedAnswer({
    required this.questionId,
    this.selectedAnswerIds = const [],
    this.textAnswer,
  });

  final String questionId;
  final List<String> selectedAnswerIds;
  final String? textAnswer;

  /// Thiếu `question_id` → null (bỏ dòng lỗi, không hỏng cả nháp).
  static QuizSavedAnswer? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['question_id'];
    if (id is! String || id.isEmpty) return null;
    final selected = raw['selected_answer_ids'];
    final text = raw['text_answer'];
    return QuizSavedAnswer(
      questionId: id,
      selectedAnswerIds: selected is List
          ? selected.whereType<String>().where((e) => e.isNotEmpty).toList()
          : const [],
      textAnswer: text is String && text.isNotEmpty ? text : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'question_id': questionId,
    'selected_answer_ids': selectedAnswerIds,
    if (textAnswer != null) 'text_answer': textAnswer,
  };

  @override
  List<Object?> get props => [questionId, selectedAnswerIds, textAnswer];
}

/// `GET /api/attempts/:attemptId/progress` — chỉ phần cần để làm tiếp.
class QuizAttemptDraft extends Equatable {
  const QuizAttemptDraft({
    required this.attemptId,
    required this.isCompleted,
    this.startedAt,
    this.savedAnswers = const [],
  });

  final String attemptId;

  /// Đã nộp → không làm tiếp được (server trả `saved_answers: []`)
  final bool isCompleted;
  final DateTime? startedAt;
  final List<QuizSavedAnswer> savedAnswers;

  /// `saved_answers` vắng (backend cũ) hoặc hỏng → coi như chưa lưu gì.
  static QuizAttemptDraft? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    if (id is! String || id.isEmpty) return null;
    final saved = raw['saved_answers'];
    final started = raw['started_at'];
    return QuizAttemptDraft(
      attemptId: id,
      isCompleted: raw['completed_at'] != null,
      startedAt: started is String ? DateTime.tryParse(started) : null,
      savedAnswers: saved is List
          ? saved
                .map(QuizSavedAnswer.tryParse)
                .whereType<QuizSavedAnswer>()
                .toList()
          : const [],
    );
  }

  @override
  List<Object?> get props => [attemptId, isCompleted, startedAt, savedAnswers];
}

/// Lượt đang làm dở được nhớ trên máy (theo user + quiz) để mở lại bài.
class QuizActiveAttempt extends Equatable {
  const QuizActiveAttempt({
    required this.attemptId,
    required this.timeLimitMinutes,
  });

  final String attemptId;
  final int timeLimitMinutes;

  @override
  List<Object?> get props => [attemptId, timeLimitMinutes];
}

/// Dữ liệu để làm tiếp lượt dở: câu hỏi + nháp đã lưu.
class QuizResumeData extends Equatable {
  const QuizResumeData({
    required this.attemptId,
    required this.questions,
    required this.timeLimitMinutes,
    required this.savedAnswers,
    this.startedAt,
  });

  final String attemptId;
  final List<QuizQuestionModel> questions;
  final int timeLimitMinutes;
  final List<QuizSavedAnswer> savedAnswers;
  final DateTime? startedAt;

  @override
  List<Object?> get props => [
    attemptId,
    questions,
    timeLimitMinutes,
    savedAnswers,
    startedAt,
  ];
}
