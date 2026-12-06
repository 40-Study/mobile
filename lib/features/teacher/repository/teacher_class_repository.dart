import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/models/teacher_class_input.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_start_now_api.dart';

/// Tab Tổng quan của lớp; mỗi nguồn lỗi riêng thì null ("–"), không chặn tab.
class TeacherClassOverviewData {
  const TeacherClassOverviewData({
    this.sessions,
    this.teachers,
    this.assignments,
    this.columns,
    this.pending = 0,
  });
  final List<Map<String, dynamic>>? sessions;
  final List<Map<String, dynamic>>? teachers;

  /// Số bài tập của lớp.
  final int? assignments;

  /// Số cột sổ điểm (kể cả cột ảo, khớp màn Sổ điểm).
  final int? columns;

  /// Số đơn xin vắng chờ duyệt của lớp.
  final int pending;
}

/// Tab Buổi: buổi học + lịch cố định của lớp.
class TeacherClassSessionsData {
  const TeacherClassSessionsData(this.sessions, this.schedules);
  final List<Map<String, dynamic>> sessions;
  final List<Map<String, dynamic>> schedules;
}

/// Kết quả gọi Dạy ngay; [retrySessionId] = buổi BE giữ lại khi trả
/// ERR_ROOM_NOT_OPEN (thử lại phải gửi kèm, không tạo buổi mới).
class TeacherStartNowAttempt {
  const TeacherStartNowAttempt(this.result, {this.retrySessionId});
  final ApiResult<TeacherStartNowResult> result;
  final String? retrySessionId;
}

/// Lớp + lịch dạy của giáo viên (bọc `teacher_core.dart`).
abstract class TeacherClassRepository {
  /// GET /classes/:id.
  Future<ApiResult<TeacherClassData>> classDetail(String classId);

  /// GET /classes/me.
  Future<ApiResult<List<TeacherClassData>>> assignedClasses();

  /// Buổi dạy trong [from]..[to] thuộc scope [organizationId].
  Future<ApiResult<List<TeacherOccurrence>>> timetable({
    required String? organizationId,
    required DateTime from,
    required DateTime to,
  });

  /// Quyền sửa lịch của lớp [detail] (lỗi quyền → false, không thành failure).
  Future<ApiResult<bool>> scheduleWriteAccess(
    TeacherClassData detail, {
    String? activeOrganizationId,
  });

  /// GET /classes (đủ mọi trang): lớp người dùng được truy cập.
  Future<ApiResult<List<TeacherClassData>>> accessibleClasses();

  /// Quyền ghi bài tập: đúng người dạy lớp (hoặc chủ khoá), không chỉ
  /// can_manage.
  Future<ApiResult<bool>> assignmentWriteAccess(TeacherClassData detail);

  /// POST /classes — lớp cá nhân mới.
  Future<ApiResult<void>> createClass(TeacherClassInput input);

  /// PUT /classes/:id.
  Future<ApiResult<void>> updateClass(String classId, TeacherClassInput input);

  /// Số liệu tab Tổng quan (không bao giờ failure: nguồn lỗi → null).
  Future<ApiResult<TeacherClassOverviewData>> classOverview(String classId);

  /// Buổi học (đủ mọi trang) + lịch cố định, tải song song.
  Future<ApiResult<TeacherClassSessionsData>> classSessions(String classId);

  /// GET /classes/:id/students (đủ mọi trang).
  Future<ApiResult<List<Map<String, dynamic>>>> classStudents(String classId);

  /// Chuyên cần cả kỳ của lớp.
  Future<ApiResult<TeacherClassAttendance>> classAttendance(String classId);

  /// Tìm học sinh ghi danh được / giáo viên phân công được theo [keyword].
  Future<ApiResult<List<Map<String, dynamic>>>> searchMembers(
    String classId, {
    required bool teachers,
    required String keyword,
  });

  /// Thêm học sinh / giáo viên ([role] chỉ cho giáo viên).
  Future<ApiResult<void>> addMember(
    String classId, {
    required bool teachers,
    required Object? personId,
    String? role,
  });

  /// Xoá học sinh / giáo viên khỏi lớp.
  Future<ApiResult<void>> removeMember(
    String classId, {
    required bool teachers,
    required String memberId,
  });

  /// PUT /classes/:id/teachers/:tid {role: primary}.
  Future<ApiResult<void>> makePrimary(String classId, String memberId);

  /// POST /classes/:id/sessions/start-now.
  Future<TeacherStartNowAttempt> startNow(
    String classId, {
    required int durationMinutes,
    String topic = '',
    String? sessionId,
  });
}
