import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/di/di_container.dart';

/// Trạng thái đơn xin gia hạn (`extension_requests.status`).
enum ExtensionRequestStatus {
  pending,
  approved,
  rejected;

  static ExtensionRequestStatus? parse(Object? raw) => switch (raw) {
    'pending' => pending,
    'approved' => approved,
    'rejected' => rejected,
    _ => null,
  };
}

/// Đơn xin gia hạn của chính học viên (`dto.ExtensionRequestDTO`).
final class StudentExtensionRequest extends Equatable {
  const StudentExtensionRequest({
    required this.id,
    required this.status,
    required this.reason,
    required this.createdAt,
    this.requestedUntil,
    this.reviewedAt,
    this.reviewNote,
    this.approvedUntil,
  });

  final String id;
  final ExtensionRequestStatus status;
  final String reason;
  final DateTime createdAt;
  final DateTime? requestedUntil;
  final DateTime? reviewedAt;

  /// Ghi chú của giáo viên khi duyệt/từ chối.
  final String? reviewNote;

  /// Hạn được duyệt; vắng khi chưa duyệt.
  final DateTime? approvedUntil;

  /// Thiếu id/status/created_at → null.
  static StudentExtensionRequest? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString() ?? '';
    final status = ExtensionRequestStatus.parse(raw['status']);
    final createdAt = _time(raw['created_at']);
    if (id.isEmpty || status == null || createdAt == null) return null;
    final note = raw['review_note']?.toString().trim();
    return StudentExtensionRequest(
      id: id,
      status: status,
      reason: raw['reason']?.toString() ?? '',
      createdAt: createdAt,
      requestedUntil: _time(raw['requested_until']),
      reviewedAt: _time(raw['reviewed_at']),
      reviewNote: note == null || note.isEmpty ? null : note,
      approvedUntil: _time(raw['approved_until']),
    );
  }

  static DateTime? _time(Object? v) => DateTime.tryParse(v?.toString() ?? '');

  @override
  List<Object?> get props => [
    id,
    status,
    reason,
    createdAt,
    requestedUntil,
    reviewedAt,
    reviewNote,
    approvedUntil,
  ];
}

/// Mã lỗi nghiệp vụ (service/assignment_manage_extension.go).
abstract final class ExtensionErrorCode {
  static const exists = 'EXTENSION_REQUEST_EXISTS';
  static const noDeadline = 'ASSIGNMENT_NO_DEADLINE';
  static const untilInvalid = 'EXTENSION_UNTIL_INVALID';
  static const tooLong = 'EXTENSION_TOO_LONG';
  static const invalidTime = 'ERR_INVALID_TIME';
  static const classArchived = 'CLASS_ARCHIVED';
  static const forbidden = 'ERR_FORBIDDEN';
}

/// Hạn xin tối đa sau hạn nộp gốc (`extensionMaxAfterDue`).
const kExtensionMaxAfterDue = Duration(days: 30);

/// Lý do tối đa 1000 ký tự (`CreateExtensionRequestDTO`).
const kExtensionReasonMaxLength = 1000;

/// Xin gia hạn bài tập phía học viên: GET/POST
/// `/api/assignments/:id/extension-requests`. Envelope `{data}`.
class AssignmentExtensionRepository {
  AssignmentExtensionRepository(this._dio);

  final Dio _dio;

  /// Đơn của chính học viên, mới nhất trước (server sắp created_at DESC).
  Future<ApiResult<List<StudentExtensionRequest>>> list(
    String assignmentId,
  ) async {
    try {
      final response = await _dio.get<dynamic>(
        '/api/assignments/$assignmentId/extension-requests',
      );
      final body = response.data;
      final data = body is Map ? body['data'] : null;
      if (data != null && data is! List) {
        return const Result.failure(UnknownFailure());
      }
      final items = <StudentExtensionRequest>[
        for (final raw in (data as List?) ?? const [])
          ?StudentExtensionRequest.tryParse(raw),
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return Result.success(items);
    } on DioException catch (error) {
      return Result.failure(_failure(error));
    }
  }

  /// Gửi đơn; [until] đổi sang RFC3339 UTC.
  Future<ApiResult<StudentExtensionRequest>> create(
    String assignmentId, {
    required String reason,
    required DateTime until,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        '/api/assignments/$assignmentId/extension-requests',
        data: {'reason': reason.trim(), 'requested_until': _rfc3339(until)},
      );
      final body = response.data;
      final item = StudentExtensionRequest.tryParse(
        body is Map ? body['data'] : null,
      );
      return item == null
          ? const Result.failure(UnknownFailure())
          : Result.success(item);
    } on DioException catch (error) {
      return Result.failure(_failure(error));
    }
  }

  // Backend parse `time.RFC3339`: gửi UTC, bỏ mili giây
  static String _rfc3339(DateTime t) {
    final u = t.toUtc();
    return DateTime.utc(
      u.year,
      u.month,
      u.day,
      u.hour,
      u.minute,
      u.second,
    ).toIso8601String();
  }

  static Failure _failure(DioException error) {
    final mapped = error.error;
    return mapped is Failure ? mapped : DioErrorMapper.map(error);
  }
}

/// Repository dựng từ Dio trong container; null khi app chưa dựng DI
/// (widget test thuần) → màn ẩn phần xin gia hạn.
AssignmentExtensionRepository? assignmentExtensionRepositoryOrNull() {
  if (diContainer.isRegistered<AssignmentExtensionRepository>()) {
    return diContainer<AssignmentExtensionRepository>();
  }
  if (!diContainer.isRegistered<Dio>()) return null;
  return AssignmentExtensionRepository(diContainer<Dio>());
}
