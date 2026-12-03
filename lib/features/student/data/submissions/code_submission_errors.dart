import 'package:study/core/error/failures.dart';

/// Field trong `ServerFailure.errors` giữ `retry_after` (giây) của 429.
const codeRetryAfterField = 'retry_after';

/// Số giây phải chờ khi chạm rate limit (nếu backend trả).
int? codeRetryAfter(Failure failure) {
  if (failure is! ServerFailure) return null;
  for (final e in failure.errors ?? const <ValidationError>[]) {
    if (e.field == codeRetryAfterField) return int.tryParse(e.message);
  }
  return null;
}

/// Lỗi chạy / nộp code theo mã backend (submission_handler, lesson/contest code).
enum CodeErrorKind {
  judgeBusy,
  judgeUnavailable,
  deadlinePassed,
  lateWindowClosed,
  languageNotAllowed,
  noTestCases,
  invalidCode,
  classArchived,
  partnerLocked,
  lessonLocked,
  notFound,
  contestEnded,
  contestNotJoined,
  contestNotActive,
  rateLimited,
  network,
  session,
  unknown,
}

CodeErrorKind codeErrorOf(Failure failure) => switch (failure) {
  NetworkFailure() => CodeErrorKind.network,
  UnauthorizedFailure() => CodeErrorKind.session,
  ServerFailure(:final code, :final statusCode, :final errors) =>
    switch (code) {
      'JUDGE_BUSY' => CodeErrorKind.judgeBusy,
      'JUDGE_UNAVAILABLE' => CodeErrorKind.judgeUnavailable,
      'ASSIGNMENT_DEADLINE_PASSED' => CodeErrorKind.deadlinePassed,
      'ASSIGNMENT_LATE_WINDOW_CLOSED' => CodeErrorKind.lateWindowClosed,
      'ERR_LANGUAGE_NOT_ALLOWED' ||
      'ERR_LANGUAGE_UNSUPPORTED' => CodeErrorKind.languageNotAllowed,
      'ASSIGNMENT_NO_TEST_CASES' => CodeErrorKind.noTestCases,
      'CLASS_ARCHIVED' => CodeErrorKind.classArchived,
      'PARTNER_FEE_EXPIRED' => CodeErrorKind.partnerLocked,
      'LESSON_LOCKED' => CodeErrorKind.lessonLocked,
      'EXERCISE_NOT_FOUND' || 'CONTEST_NOT_FOUND' => CodeErrorKind.notFound,
      'CONTEST_DEADLINE_PASSED' ||
      'CONTEST_ALREADY_SUBMITTED' => CodeErrorKind.contestEnded,
      'CONTEST_NOT_JOINED' => CodeErrorKind.contestNotJoined,
      'CONTEST_NOT_ACTIVE' => CodeErrorKind.contestNotActive,
      _ when statusCode == 429 => CodeErrorKind.rateLimited,
      _ when statusCode == 404 => CodeErrorKind.notFound,
      // Lỗi kiểm tra đầu vào (field code/tests/language) → 400 kèm errors
      _ when statusCode == 400 && _hasField(errors, 'code') =>
        CodeErrorKind.invalidCode,
      _ when statusCode == 400 && _hasField(errors, 'tests') =>
        CodeErrorKind.noTestCases,
      _ when statusCode == 400 && _hasField(errors, 'language') =>
        CodeErrorKind.languageNotAllowed,
      _ => CodeErrorKind.unknown,
    },
  _ => CodeErrorKind.unknown,
};

bool _hasField(List<ValidationError>? errors, String field) =>
    errors?.any((e) => e.field == field) ?? false;
