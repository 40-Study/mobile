import 'package:dio/dio.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

/// API cho xin vắng từ phụ huynh (teacher duyệt)
class TeacherAbsenceRequestApi extends TeacherApi {
  TeacherAbsenceRequestApi(this.backend) : super(dio: backend.dio);

  final TeacherApi backend;
  static const _basePath = '/absence-requests';

  /// Lấy danh sách đơn xin vắng
  Future<AbsenceRequestListResponse> list({
    String? status,
    String? classId,
    int page = 1,
    int pageSize = 20,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'page_size': pageSize,
      if (status != null) 'status': status,
      if (classId != null) 'class_id': classId,
    };
    final response = await backend.get(_basePath, query: query);
    return AbsenceRequestListResponse.fromJson(teacherMap(response));
  }

  /// Duyệt đơn xin vắng
  Future<AbsenceRequest> approve(String id) async {
    final response = await backend.post('$_basePath/$id/approve');
    return AbsenceRequest.fromJson(teacherMap(response));
  }

  /// Từ chối đơn xin vắng
  Future<AbsenceRequest> reject(String id, {String? note}) async {
    final response = await backend.post(
      '$_basePath/$id/reject',
      data: note != null ? {'note': note} : null,
    );
    return AbsenceRequest.fromJson(teacherMap(response));
  }
}

/// Response wrapper cho list
class AbsenceRequestListResponse {
  const AbsenceRequestListResponse({
    required this.items,
    required this.total,
  });

  factory AbsenceRequestListResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final items = teacherList(data, keys: ['absence_requests', 'items'])
        .map(AbsenceRequest.fromJson)
        .toList();
    return AbsenceRequestListResponse(
      items: items,
      total: data['total'] as int? ?? items.length,
    );
  }

  final List<AbsenceRequest> items;
  final int total;
}

/// Model cho đơn xin vắng
class AbsenceRequest {
  const AbsenceRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.parentId,
    required this.parentName,
    required this.sessionId,
    required this.classId,
    required this.className,
    required this.sessionNumber,
    required this.sessionDate,
    required this.startTime,
    required this.endTime,
    required this.reason,
    required this.status,
    this.reviewNote,
    this.reviewedBy,
    this.reviewedAt,
    required this.createdAt,
  });

  factory AbsenceRequest.fromJson(Map<String, dynamic> json) {
    return AbsenceRequest(
      id: '${json['id']}',
      studentId: '${json['student_id'] ?? ''}',
      studentName: '${json['student_name'] ?? ''}',
      parentId: '${json['parent_id'] ?? ''}',
      parentName: '${json['parent_name'] ?? ''}',
      sessionId: '${json['session_id'] ?? ''}',
      classId: '${json['class_id'] ?? ''}',
      className: '${json['class_name'] ?? ''}',
      sessionNumber: (json['session_number'] as num?)?.toInt() ?? 0,
      sessionDate:
          DateTime.tryParse('${json['session_date']}') ?? DateTime.now(),
      startTime: teacherTime(json['start_time']),
      endTime: teacherTime(json['end_time']),
      reason: '${json['reason'] ?? ''}',
      status: '${json['status'] ?? 'pending'}',
      reviewNote: json['review_note']?.toString(),
      reviewedBy: json['reviewed_by']?.toString(),
      reviewedAt: DateTime.tryParse('${json['reviewed_at']}'),
      createdAt: DateTime.tryParse('${json['created_at']}') ?? DateTime.now(),
    );
  }

  final String id;
  final String studentId;
  final String studentName;
  final String parentId;
  final String parentName;
  final String sessionId;
  final String classId;
  final String className;
  final int sessionNumber;
  final DateTime sessionDate;
  final String startTime;
  final String endTime;
  final String reason;
  final String status; // pending | approved | rejected | cancelled
  final String? reviewNote;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final DateTime createdAt;

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';
}

/// Error messages theo status code
String absenceRequestErrorMessage(Object error) {
  if (error is DioException) {
    final response = error.response;
    final statusCode = response?.statusCode;

    // Giữ message gốc từ backend nếu có
    if (statusCode == 409 || statusCode == 403) {
      final data = response?.data;
      if (data is Map) {
        final message = data['message'] ?? data['error'];
        if (message is String && message.isNotEmpty) {
          return message;
        }
      }
      // Fallback message
      return statusCode == 409
          ? 'Đơn này đã được xử lý trước đó.'
          : 'Bạn không có quyền duyệt đơn này.';
    }
    return teacherErrorMessage(error);
  }
  return teacherErrorMessage(error);
}
