import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/l10n/app_localizations.dart';

/// Text cho [failure] từ `teacherFailureOf`; cùng kết quả với
/// [teacherErrorMessage] trên exception gốc.
String teacherFailureMessage(Failure failure, {AppLocalizations? l10n}) {
  final t = teacherL10n(l10n);

  return switch (failure) {
    ServerFailure() => _serverText(failure, t),
    NetworkFailure(kind: NetworkFailureKind.timeout) => t.teacherErrorTimeout,
    NetworkFailure() => t.teacherErrorServerUnavailable,
    UnauthorizedFailure() => t.teacherErrorSessionExpired,
    UnknownFailure(:final message) =>
      message == null || message == const UnknownFailure().message
          ? t.teacherErrorGeneric
          : message,
    CacheFailure() => t.teacherErrorGeneric,
  };
}

String _serverText(ServerFailure failure, AppLocalizations t) {
  final code = failure.code;
  if (code != null && code.startsWith(teacherFailureCodePrefix)) {
    final name = code.substring(teacherFailureCodePrefix.length);
    for (final value in TeacherErrorCode.values) {
      if (value.name == name) return value.text(t);
    }

    return t.teacherErrorGeneric;
  }
  final known = teacherKnownCodeText(code, t);
  if (known != null) return known;
  if ((failure.statusCode ?? 500) < 500) {
    final errors = failure.errors;
    if (errors != null && errors.isNotEmpty) {
      final first = errors.first;

      return teacherValidationText((
        message: first.message,
        field: first.field,
      ), t);
    }
    final message = failure.message;
    if (message != null) return message;
  }

  return teacherHttpStatusText(failure.statusCode, t);
}

/// Lỗi ghi hình: BE trả 503 RECORDING_UNAVAILABLE khi chưa cấu hình egress.
String teacherLiveRecordingFailureText(Failure failure, AppLocalizations l10n) {
  final code = failure is ServerFailure ? failure.code : null;
  return switch (code) {
    'RECORDING_UNAVAILABLE' => l10n.teacherLiveRecUnavailable,
    'RECORDING_ACTIVE' => l10n.teacherLiveRecAlreadyOn,
    'RECORDING_LIMIT_REACHED' => l10n.teacherLiveRecLimit,
    'RECORDING_IMPORT_BUSY' => l10n.teacherLiveRecImportBusy,
    'RECORDING_IMPORT_PENDING' => l10n.teacherLiveRecImportPendingError,
    _ => teacherFailureMessage(failure, l10n: l10n),
  };
}
