import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/submissions/code_submission_errors.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Map model code → chuỗi l10n / màu dùng chung các màn code.
extension CodeL10n on AppLocalizations {
  String codeVerdict(CodeVerdict v) => switch (v) {
    CodeVerdict.accepted => studentCodeVerdictAccepted,
    CodeVerdict.wrongAnswer => studentCodeVerdictWrongAnswer,
    CodeVerdict.timeLimit => studentCodeVerdictTimeLimit,
    CodeVerdict.memoryLimit => studentCodeVerdictMemoryLimit,
    CodeVerdict.runtimeError => studentCodeVerdictRuntimeError,
    CodeVerdict.compilationError => studentCodeVerdictCompilationError,
    CodeVerdict.pending => studentCodeVerdictPending,
    CodeVerdict.judgeUnavailable => studentCodeVerdictJudgeUnavailable,
    CodeVerdict.noTestCases => studentCodeVerdictNoTests,
    CodeVerdict.unknown => studentCodeVerdictUnknown,
  };

  /// Trạng thái 1–2 từ của một test.
  String codeTestStatus(CodeVerdict v) => switch (v) {
    CodeVerdict.accepted => studentCodeTestPassed,
    CodeVerdict.wrongAnswer => studentCodeTestFailed,
    CodeVerdict.timeLimit => studentCodeTestTimeout,
    CodeVerdict.memoryLimit => studentCodeTestMemory,
    CodeVerdict.runtimeError => studentCodeTestRuntime,
    CodeVerdict.compilationError => studentCodeTestCompile,
    _ => studentCodeTestNotRun,
  };

  String codeError(Failure failure) => switch (codeErrorOf(failure)) {
    CodeErrorKind.judgeBusy => studentCodeErrJudgeBusy,
    CodeErrorKind.judgeUnavailable => studentCodeErrJudgeUnavailable,
    CodeErrorKind.deadlinePassed => studentCodeErrDeadline,
    CodeErrorKind.lateWindowClosed => studentCodeErrLateClosed,
    CodeErrorKind.languageNotAllowed => studentCodeErrLanguage,
    CodeErrorKind.noTestCases => studentCodeErrNoTests,
    CodeErrorKind.invalidCode => studentCodeErrInvalidCode,
    CodeErrorKind.classArchived => studentCodeErrArchived,
    CodeErrorKind.partnerLocked => studentCodeErrPartnerLocked,
    CodeErrorKind.lessonLocked => studentCodeErrLessonLocked,
    CodeErrorKind.notFound => studentCodeErrNotFound,
    CodeErrorKind.contestEnded => studentCodeErrContestEnded,
    CodeErrorKind.contestNotJoined => studentCodeErrContestNotJoined,
    CodeErrorKind.contestNotActive => studentCodeErrContestNotActive,
    CodeErrorKind.rateLimited => switch (codeRetryAfter(failure)) {
      final int seconds when seconds > 0 => studentCodeErrRateLimitedWait(
        seconds,
      ),
      _ => studentCodeErrRateLimited,
    },
    CodeErrorKind.network => studentCodeErrNetwork,
    CodeErrorKind.session => studentCodeErrSession,
    CodeErrorKind.unknown => studentCodeErrUnknown,
  };

  String codeDifficulty(String? d) => switch (d) {
    'easy' => studentCodeDifficultyEasy,
    'hard' => studentCodeDifficultyHard,
    _ => studentCodeDifficultyMedium,
  };
}

/// Màu chữ theo verdict: xanh đạt, đỏ sai/lỗi, cam quá giờ/bộ nhớ.
Color codeVerdictColor(BuildContext context, CodeVerdict v) {
  final cs = Theme.of(context).colorScheme;
  final tokens = context.tokens;
  return switch (v) {
    CodeVerdict.accepted => tokens.success,
    CodeVerdict.timeLimit || CodeVerdict.memoryLimit => tokens.warningText,
    CodeVerdict.pending => cs.primary,
    CodeVerdict.noTestCases || CodeVerdict.unknown => cs.onSurfaceVariant,
    _ => cs.error,
  };
}

String formatCodeDateTime(DateTime value) =>
    DateFormat('HH:mm dd/MM').format(value.toLocal());

String formatCodeClock(DateTime value) =>
    DateFormat('HH:mm').format(value.toLocal());

/// hh:mm:ss cho đồng hồ đếm ngược.
String formatCountdown(Duration d) {
  final s = d.isNegative ? 0 : d.inSeconds;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(s ~/ 3600)}:${two(s % 3600 ~/ 60)}:${two(s % 60)}';
}

/// Dòng lỗi biên dịch từ compile output (Python `line N`, gcc/javac `file:N:`).
int? compileErrorLine(String? output) {
  if (output == null) return null;
  final py = RegExp(r'line (\d+)').firstMatch(output);
  if (py != null) return int.tryParse(py.group(1)!);
  final c = RegExp(
    r'^[^\s:]+\.\w+:(\d+)(?::\d+)?:',
    multiLine: true,
  ).firstMatch(output);
  return c == null ? null : int.tryParse(c.group(1)!);
}
