import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:study/features/personal_event/data/personal_event.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';

part 'teacher_schedule_data.freezed.dart';

/// Lịch tuần/tháng: lớp trong scope + buổi + lịch riêng của khoảng đang xem.
@freezed
abstract class TeacherScheduleData with _$TeacherScheduleData {
  const factory TeacherScheduleData({
    required List<TeacherClassData> classes,

    /// Đã sắp theo ngày + giờ; gồm cả buổi huỷ (hiện xám).
    required List<TeacherOccurrence> sessions,

    /// Lịch riêng (GET /me/events); lỗi tải thì rỗng.
    @Default(<PersonalEvent>[]) List<PersonalEvent> events,
  }) = _TeacherScheduleData;
}

/// Dữ liệu mở màn điểm danh.
@freezed
abstract class TeacherAttendanceSheet with _$TeacherAttendanceSheet {
  const factory TeacherAttendanceSheet({
    /// Chi tiết buổi (giờ bắt đầu, viewer); null = không tải được.
    Map<String, dynamic>? session,

    /// Quyền ghi điểm danh theo buổi (`teacherCanMarkAttendance`).
    required bool canMark,
    @Default(<Map<String, dynamic>>[]) List<Map<String, dynamic>> students,
    @Default(<String, TeacherSavedAttendance>{})
    Map<String, TeacherSavedAttendance> saved,

    /// HS có đơn xin vắng đã duyệt → gợi ý "Có phép".
    @Default(<String>{}) Set<String> excused,
  }) = _TeacherAttendanceSheet;
}

/// Dữ liệu chi tiết buổi.
@freezed
abstract class TeacherSessionData with _$TeacherSessionData {
  const factory TeacherSessionData({
    /// Chi tiết lớp; `json['_schedule_write']` = quyền sửa lịch.
    required TeacherClassData detail,
    required Map<String, dynamic> session,
    @Default(<TeacherAbsenceRequest>[]) List<TeacherAbsenceRequest> absences,

    /// Bản ghi điểm danh (chỉ buổi đã xong; null = chưa tải/không tải được).
    Map<String, TeacherSavedAttendance>? attendance,
  }) = _TeacherSessionData;
}
