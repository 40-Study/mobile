import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:study/di/di_container.dart';
import 'package:study/l10n/app_localizations.dart';

/// Reuses the application's authenticated Dio and token-refresh lifecycle.
class TeacherApi {
  TeacherApi({Dio? dio}) : dio = dio ?? diContainer<Dio>();
  final Dio dio;

  String _path(String path) => path.startsWith('/api/')
      ? path
      : '/api${path.startsWith('/') ? path : '/$path'}';

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async =>
      (await dio.get<dynamic>(_path(path), queryParameters: query)).data;
  Future<dynamic> post(String path, {dynamic data}) async =>
      (await dio.post<dynamic>(_path(path), data: data)).data;
  Future<dynamic> put(String path, {dynamic data}) async =>
      (await dio.put<dynamic>(_path(path), data: data)).data;
  Future<dynamic> patch(String path, {dynamic data}) async =>
      (await dio.patch<dynamic>(_path(path), data: data)).data;
  Future<dynamic> delete(String path, {dynamic data}) async =>
      (await dio.delete<dynamic>(_path(path), data: data)).data;

  /// POST multipart có tiến độ + huỷ (upload tài liệu).
  Future<dynamic> upload(
    String path,
    FormData data, {
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async => (await dio.post<dynamic>(
    _path(path),
    data: data,
    onSendProgress: onSendProgress,
    cancelToken: cancelToken,
  )).data;
}

Map<String, dynamic> teacherMap(dynamic value) {
  if (value is! Map) return <String, dynamic>{};
  final map = Map<String, dynamic>.from(value);
  if (map['data'] is Map && !map.containsKey('id')) {
    return Map<String, dynamic>.from(map['data'] as Map);
  }
  return map;
}

List<Map<String, dynamic>> teacherList(
  dynamic value, {
  List<String> keys = const [],
}) {
  if (value is List)
    return value
        .whereType<Map<dynamic, dynamic>>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  if (value is! Map) return [];
  for (final key in [...keys, 'data', 'items']) {
    final child = value[key];
    if (child is List) return teacherList(child);
    if (child is Map) {
      final result = teacherList(child, keys: keys);
      if (result.isNotEmpty) return result;
    }
  }
  return [];
}

/// Fallback `vi` khi caller chưa truyền l10n (data layer không có context).
AppLocalizations teacherL10n([AppLocalizations? l10n]) =>
    l10n ?? lookupAppLocalizations(const Locale('vi'));

/// Mã lỗi nội bộ của teacher data layer, map ra text ở [teacherErrorMessage].
enum TeacherErrorCode {
  workplaceInactiveMember,
  workplaceUnavailable,
  noNewSession,
  videoMismatch,
  uploadSessionInvalid,
  storageUrlInvalid,
  chunkUnconfirmed;

  String text(AppLocalizations l10n) => switch (this) {
    workplaceInactiveMember => l10n.teacherErrorWorkplaceInactiveMember,
    workplaceUnavailable => l10n.teacherErrorWorkplaceUnavailable,
    noNewSession => l10n.teacherErrorNoNewSession,
    videoMismatch => l10n.teacherErrorVideoMismatch,
    uploadSessionInvalid => l10n.teacherErrorUploadSessionInvalid,
    storageUrlInvalid => l10n.teacherErrorStorageUrlInvalid,
    chunkUnconfirmed => l10n.teacherErrorChunkUnconfirmed,
  };
}

/// Giữ kiểu FormatException cho caller cũ; message mặc định là bản `vi`.
class TeacherFormatException extends FormatException {
  TeacherFormatException(this.code) : super(code.text(teacherL10n()));
  final TeacherErrorCode code;
}

// Mã lỗi dạng `CLASS_ARCHIVED` (BE trả ở `code`, đôi khi ở `message`/`error`)
final _errorCodePattern = RegExp(r'^[A-Z][A-Z0-9_]{2,}$');

/// Mã lỗi BE của [error] (vd `CLASS_ARCHIVED`); null nếu không có.
String? teacherErrorCode(Object error) {
  if (error is! DioException) return null;
  final body = error.response?.data;
  if (body is! Map) return null;
  for (final key in const ['code', 'error', 'message']) {
    final value = body[key];
    if (value is String && _errorCodePattern.hasMatch(value)) return value;
  }
  return null;
}

// Text mobile cho mã BE đã biết; null = để luồng chung xử lý
String? _knownCodeText(String? code, AppLocalizations t) => switch (code) {
  'PLATFORM_FEE_EXPIRED' => t.teacherErrorPlatformFeeExpired,
  'CLASS_ARCHIVED' => t.teacherErrorClassArchived,
  'LIVESTREAM_STATE_CONFLICT' => t.teacherErrorLiveStateConflict,
  'ATTACHMENT_TYPE_NOT_ALLOWED' => t.teacherAttachTypeError,
  'ATTACHMENT_TOO_LARGE' => t.teacherAttachSizeError,
  'NOT_COURSE_OWNER' => t.teacherAttachNotOwner,
  'GRADES_FINALIZED' => t.teacherGradeLockedError,
  'ARTICLE_BODY_REQUIRED' => t.teacherContentArticleRequired,
  'ARTICLE_BODY_TOO_LONG' => t.teacherContentArticleMax,
  'ERR_LIVE_NOT_ENDED' => t.teacherEvalNotEnded,
  'RATE_LIMITED' => t.teacherErrorRateLimited,
  // Quản lý bài tập (assignment_manage_*.go)
  'ASSIGNMENT_NOT_PUBLISHED' => t.teacherManageErrNotPublished,
  'ASSIGNMENT_NO_CLASS' => t.teacherManageErrNoClass,
  'ASSIGNMENT_ALREADY_CLOSED' => t.teacherManageErrAlreadyClosed,
  'ASSIGNMENT_NOT_CLOSED' => t.teacherManageErrNotClosed,
  'ASSIGNMENT_NOT_OVERDUE' => t.teacherManageErrNotOverdue,
  'ASSIGNMENT_NO_DEADLINE' => t.teacherManageErrNoDeadline,
  'ASSIGNMENT_NOT_AUTO_JUDGED' => t.teacherManageErrNotAutoJudged,
  'ASSIGNMENT_NO_TEST_CASES' => t.teacherManageErrNoTestCases,
  'ASSIGNMENT_CLOSED' => t.teacherManageErrClosed,
  'ASSIGNMENT_DEADLINE_PASSED' ||
  'ASSIGNMENT_LATE_WINDOW_CLOSED' => t.teacherManageErrDeadlinePassed,
  'REMINDER_COOLDOWN' => t.teacherManageErrReminderCooldown,
  'NOTHING_TO_REMIND' => t.teacherManageErrNothingToRemind,
  'STUDENT_NOT_IN_CLASS' => t.teacherManageErrStudentNotInClass,
  'EXTEND_NOT_LATER' => t.teacherManageErrExtendNotLater,
  'EXTENSION_REQUEST_EXISTS' => t.teacherManageErrExtensionExists,
  'EXTENSION_REQUEST_NOT_PENDING' => t.teacherManageErrExtensionNotPending,
  'EXTENSION_UNTIL_INVALID' => t.teacherManageErrExtensionUntil,
  'EXTENSION_TOO_LONG' => t.teacherManageErrExtensionTooLong,
  'ERR_DUE_DATE_IN_PAST' => t.teacherManageErrDueInPast,
  // Bài tập: thời điểm sai RFC3339 / bắt đầu không trước hạn nộp
  'ERR_INVALID_TIME' => t.teacherAssignmentInvalidTimes,
  'ERR_INVALID_TIME_RANGE' => t.teacherAssignmentDeadlineAfterStart,
  // Dạy ngay: trùng lịch giữ câu server (có giờ + gợi ý), mã còn lại dịch ở đây
  'ERR_ROOM_BUSY' => t.teacherGenerateSkippedRoomBusy,
  'ERR_CLASS_NOT_ACTIVE' => t.teacherStartNowClassNotActive,
  'ERR_CLASS_NO_TEACHER' => t.teacherStartNowNoTeacher,
  'ERR_START_NOW_TOO_LATE' => t.teacherStartNowTooLate,
  'ERR_ROOM_NOT_OPEN' => t.teacherStartNowRoomNotOpen,
  'ERR_VALIDATION' ||
  'VALIDATION_FAILED' ||
  'ERR_INVALID_REQUEST' => t.teacherErrorValidation,
  _ => null,
};

// Dump của go-playground/validator: "Key: 'X.Field' Error:Field validation ..."
final _validatorDump = RegExp(r"Key: '[\w.]*?(\w+)' Error:Field validation");
const _technicalHints = [
  'sql',
  'pq:',
  'record not found',
  'json:',
  'uuid',
  'rpc error',
  'context deadline',
  'failed to',
  'livekit',
];
const _genericMessages = {
  'validation failed',
  'unauthorized',
  'forbidden',
  'not found',
  'internal server error',
  'success',
  'ok',
};

// Câu người đọc được: có dấu tiếng Việt, hoặc câu tiếng Anh viết hoa đầu
// (err.Error() của Go thường viết thường) và không lộ chi tiết kỹ thuật.
bool _isHumanMessage(String text) {
  final value = text.trim();
  if (value.isEmpty || _errorCodePattern.hasMatch(value)) return false;
  final lower = value.toLowerCase();
  if (_genericMessages.contains(lower) ||
      value.contains("Key: '") ||
      _technicalHints.any(lower.contains)) {
    return false;
  }
  if (value.runes.any((r) => r > 127)) return true;
  final first = value[0];
  return first.toUpperCase() == first && first.toLowerCase() != first;
}

// Lỗi validate: ưu tiên câu BE đã dịch, không thì báo chung + tên field
String? _validationText(Map<dynamic, dynamic> body, AppLocalizations t) {
  final errors = body['errors'];
  if (errors is List && errors.isNotEmpty && errors.first is Map) {
    final first = errors.first as Map;
    final message = '${first['message'] ?? ''}';
    if (message.runes.any((r) => r > 127)) return message;
    final field = '${first['field'] ?? ''}';
    return field.isEmpty
        ? t.teacherErrorValidation
        : t.teacherErrorValidationField(field);
  }
  for (final key in const ['error', 'message']) {
    final match = _validatorDump.firstMatch('${body[key] ?? ''}');
    if (match != null) return t.teacherErrorValidationField(match.group(1)!);
  }
  return null;
}

String teacherErrorMessage(Object error, {AppLocalizations? l10n}) {
  final t = teacherL10n(l10n);
  if (error is DioException) {
    final status = error.response?.statusCode ?? 500;
    final body = error.response?.data;
    final known = _knownCodeText(teacherErrorCode(error), t);
    if (known != null) return known;
    if (body is Map && status < 500) {
      final validation = _validationText(body, t);
      if (validation != null) return validation;
      // Ưu tiên `message` (cho người dùng) hơn `error` (thường err.Error())
      for (final key in const ['message', 'error']) {
        final value = body[key];
        if (value is String && _isHumanMessage(value)) return value.trim();
      }
    }
    if ([
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    ].contains(error.type)) {
      return t.teacherErrorTimeout;
    }
    return switch (error.response?.statusCode) {
      400 || 422 => t.teacherErrorValidation,
      401 => t.teacherErrorSessionExpired,
      413 => t.teacherAttachSizeError,
      403 => t.teacherErrorForbidden,
      404 => t.teacherErrorNotFound,
      409 => t.teacherErrorConflict,
      _ => t.teacherErrorServerUnavailable,
    };
  }
  if (error is TeacherFormatException) return error.code.text(t);
  if (error is FormatException) return error.message;
  // StateError mang text đã dịch sẵn (read-only, scope, xác nhận...)
  if (error is StateError && error.message.isNotEmpty) return error.message;
  return t.teacherErrorGeneric;
}
