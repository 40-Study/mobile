import 'package:flutter/widgets.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/quiz_attempt_draft.dart';
import 'package:study/l10n/app_localizations.dart';

String learningFailureMessage(
  BuildContext context,
  Failure failure, {
  bool isQuiz = false,
  bool submissionFailed = false,
}) {
  final l10n = AppLocalizations.of(context)!;
  return switch (failure) {
    NetworkFailure() => l10n.errorNetworkError,
    UnauthorizedFailure() => l10n.studentSessionExpired,
    ServerFailure(code: 'QUIZ_EMPTY') => l10n.studentQuizNoQuestions,
    ServerFailure(code: 'QUIZ_MAX_ATTEMPTS') => l10n.studentQuizMaxAttempts,
    ServerFailure(code: quizLockedByContestCode) =>
      l10n.studentQuizLockedByContest,
    // Submit 403/404 khác lúc tải bài: lượt làm/quyền mất giữa chừng
    ServerFailure(statusCode: 403) when submissionFailed =>
      l10n.studentQuizSubmitForbidden,
    ServerFailure(statusCode: 404) when submissionFailed =>
      l10n.studentQuizSubmitNotFound,
    ServerFailure(statusCode: 403) when isQuiz => l10n.studentQuizForbidden,
    ServerFailure(statusCode: 404) when isQuiz => l10n.studentQuizNotFound,
    _ when submissionFailed => l10n.studentQuizSubmitFailed,
    _ when isQuiz => l10n.studentQuizLoadFailed,
    ServerFailure(statusCode: 404) => l10n.courseLoadError,
    _ => l10n.errorUnknown,
  };
}

/// Message lỗi wishlist theo Failure từ `WishlistException.failure`.
String wishlistFailureMessage(BuildContext context, Failure failure) {
  final l10n = AppLocalizations.of(context)!;
  return switch (failure) {
    UnauthorizedFailure() => l10n.studentSessionExpired,
    NetworkFailure() => l10n.studentWishlistNetworkError,
    ServerFailure(statusCode: 404) => l10n.studentWishlistCourseUnavailable,
    _ => l10n.studentWishlistUpdateFailed,
  };
}
