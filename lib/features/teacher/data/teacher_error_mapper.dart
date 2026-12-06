import 'package:dio/dio.dart';
import 'package:study/core/network/certificate_pinning.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/logger/app_logger.dart';
import 'package:study/features/teacher/data/teacher_api.dart';

/// Tiền tố `code` cho lỗi nội bộ [TeacherErrorCode]
/// (vd `teacher.noNewSession`).
const teacherFailureCodePrefix = 'teacher.';

/// Exception → [Failure] cho repository giáo viên. Chỉ giữ dữ liệu không phụ
/// thuộc locale để `teacherFailureMessage` dựng lại đúng câu của
/// [teacherErrorMessage]:
/// - `code`: mã BE (`CLASS_ARCHIVED`…) hoặc `teacher.<TeacherErrorCode>`
/// - `message`: câu BE người đọc được (chỉ khi status < 500)
/// - `errors`: gợi ý validate đầu tiên (field + câu BE)
Failure teacherFailureOf(Object error) {
  if (error is TeacherFailureException) return error.failure;
  if (error is DioException) return _dioFailure(error);
  if (error is TeacherFormatException) {
    return ServerFailure(code: '$teacherFailureCodePrefix${error.code.name}');
  }
  // FormatException/StateError mang text đã dịch sẵn → giữ nguyên
  if (error is FormatException) return UnknownFailure(error.message);
  if (error is StateError && error.message.isNotEmpty) {
    return UnknownFailure(error.message);
  }

  return const UnknownFailure();
}

/// Bọc [Failure] (từ repository) để ném qua luồng UI cũ dạng "lỗi ném ra";
/// [teacherFailureOf] trả lại đúng [failure].
class TeacherFailureException implements Exception {
  const TeacherFailureException(this.failure);
  final Failure failure;

  /// Ném [failure] của [result] (nếu có).
  static void throwIfFailed(ApiResult<void> result) {
    final failure = result.errorOrNull;
    if (failure != null) throw TeacherFailureException(failure);
  }

  @override
  String toString() => 'TeacherFailureException($failure)';
}

/// Chạy [run], bắt mọi lỗi thành [Failure] qua [teacherFailureOf].
Future<ApiResult<T>> teacherGuard<T>(Future<T> Function() run) async {
  try {
    return Result.success(await run());
  } catch (error, stack) {
    // Lỗi Dio đã được interceptor log. Lỗi nghiệp vụ mang câu cho người dùng
    // (TeacherFormatException, StateError, FormatException tự ném không có
    // `source` — vd preview chặn ghi) là luồng bình thường. Lỗi parse thật
    // (int.parse, jsonDecode…) luôn có `source` nên vẫn được log kèm stack.
    final userFacing =
        error is TeacherFailureException ||
        error is TeacherFormatException ||
        error is StateError ||
        (error is FormatException && error.source == null);
    if (error is! DioException && !userFacing) {
      AppLogger.e('Teacher repository', error, stack);
    }
    return Result.failure(teacherFailureOf(error));
  }
}

Failure _dioFailure(DioException error) {
  final response = error.response;
  final status = response?.statusCode;
  final body = response?.data;
  final code = teacherErrorCode(error);
  final readable = body is Map && (status ?? 500) < 500;
  final validation = readable ? teacherValidationHint(body) : null;
  final human = readable ? teacherHumanMessage(body) : null;
  final known = teacherKnownCodeText(code, teacherL10n()) != null;
  // Cùng thứ tự với teacherErrorMessage:
  // mã đã biết > validate > câu BE > timeout
  if (!known && validation == null && human == null) {
    if (teacherIsTimeout(error.type)) return const NetworkFailure.timeout();
    if (response == null) {
      // Sai certificate pin: Dio bọc thành `unknown` với error là
      // CertificatePinningException — báo đúng "chứng chỉ không hợp lệ".
      if (error.error is CertificatePinningException) {
        return const NetworkFailure.badCertificate();
      }
      switch (error.type) {
        case DioExceptionType.connectionError:
          return const NetworkFailure();
        case DioExceptionType.badCertificate:
          return const NetworkFailure.badCertificate();
        default:
          break;
      }
    }
  }

  return ServerFailure(
    code: code,
    statusCode: status,
    message: human,
    errors: validation == null
        ? null
        : [
            ValidationError(
              field: validation.field,
              message: validation.message,
            ),
          ],
    detail: body is Map ? body['error']?.toString() : null,
  );
}
