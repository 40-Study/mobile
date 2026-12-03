import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';

/// Format + map lỗi cho các màn cuộc thi.
abstract final class ContestFormat {
  static String dateTime(AppLocalizations l10n, DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).add_Hm().format(value.toLocal());

  static String date(AppLocalizations l10n, DateTime value) =>
      DateFormat.yMMMd(l10n.localeName).format(value.toLocal());

  static String number(AppLocalizations l10n, double value) =>
      NumberFormat('#,##0.##', l10n.localeName).format(value);

  /// Thiếu số liệu → "—", không tự tính.
  static String score(AppLocalizations l10n, double? value) =>
      value == null ? '—' : number(l10n, value);

  static String percent(AppLocalizations l10n, double? value) =>
      value == null ? '—' : '${number(l10n, value)}%';

  /// mm:ss hoặc h:mm:ss.
  static String clock(Duration value) {
    final total = value.inSeconds < 0 ? 0 : value.inSeconds;
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  static String seconds(int? value) =>
      value == null ? '—' : clock(Duration(seconds: value));

  static String phase(AppLocalizations l10n, ContestPhase phase) =>
      switch (phase) {
        ContestPhase.upcoming => l10n.studentContestPhaseUpcoming,
        ContestPhase.active => l10n.studentContestPhaseActive,
        ContestPhase.ended => l10n.studentContestPhaseEnded,
        ContestPhase.finalized => l10n.studentContestPhaseFinalized,
        ContestPhase.other => l10n.studentContestPhaseOther,
      };

  static String type(AppLocalizations l10n, ContestType type) => switch (type) {
    ContestType.quiz => l10n.studentContestTypeQuiz,
    ContestType.coding => l10n.studentContestTypeCoding,
  };

  static String joinBlock(AppLocalizations l10n, String? reason) =>
      switch (reason) {
        'LOGIN_REQUIRED' => l10n.studentContestBlockLogin,
        'ROLE_NOT_ALLOWED' => l10n.studentContestBlockRole,
        'OWNER' => l10n.studentContestBlockOwner,
        'COURSE_REQUIRED' => l10n.studentContestBlockCourse,
        'FULL' => l10n.studentContestBlockFull,
        'CLOSED' => l10n.studentContestBlockClosed,
        _ => l10n.studentContestBlockUnknown,
      };

  /// Map Failure → câu l10n theo mã lỗi contest (không hiện message server).
  static String failure(AppLocalizations l10n, Failure failure) {
    if (failure is NetworkFailure) return networkFailureText(l10n, failure);
    if (failure is UnauthorizedFailure) return l10n.studentSessionExpired;
    final status = failure is ServerFailure ? failure.statusCode : null;
    return switch (failure.code) {
      'CONTEST_NOT_FOUND' || 'ERR_INVALID_ID' => l10n.studentContestNotFound,
      'CONTEST_NOT_ACTIVE' => l10n.studentContestErrorNotActive,
      'CONTEST_NOT_JOINED' => l10n.studentContestErrorNotJoined,
      'CONTEST_ALREADY_SUBMITTED' => l10n.studentContestErrorAlreadySubmitted,
      'CONTEST_DEADLINE_PASSED' => l10n.studentContestErrorDeadline,
      'CONTEST_CLOSED' => l10n.studentContestBlockClosed,
      'CONTEST_FULL' => l10n.studentContestBlockFull,
      'CONTEST_COURSE_REQUIRED' => l10n.studentContestBlockCourse,
      'CONTEST_ROLE_NOT_ALLOWED' => l10n.studentContestBlockRole,
      'CONTEST_OWNER_CANNOT_JOIN' => l10n.studentContestBlockOwner,
      'CONTEST_LEADERBOARD_HIDDEN' => l10n.studentContestLeaderboardHidden,
      'CONTEST_RESULT_NOT_FOUND' => l10n.studentContestNoResult,
      'CONTEST_CERTIFICATE_NOT_FOUND' => l10n.studentContestCertificateNone,
      _ when status == 429 => l10n.studentContestErrorRateLimited,
      _ when status == 404 => l10n.studentContestNotFound,
      _ => l10n.errorUnknown,
    };
  }

  /// Lỗi "không có dữ liệu" hợp lệ → không hiện nút thử lại.
  static bool isTerminal(Failure failure) => const {
    'CONTEST_NOT_FOUND',
    'ERR_INVALID_ID',
    'CONTEST_LEADERBOARD_HIDDEN',
    'CONTEST_RESULT_NOT_FOUND',
    'CONTEST_CERTIFICATE_NOT_FOUND',
  }.contains(failure.code);
}
