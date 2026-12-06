import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

/// Dữ liệu riêng của tab Hôm nay (lịch trong ngày + live đang phát).
/// Đơn xin vắng và việc bài tập dùng `TeacherRequestsRepository` /
/// `TeacherAssignmentTodoRepository`.
abstract class TeacherHomeRepository {
  /// Lớp trong phạm vi + buổi học của ngày [day] (bọc `teacherScheduleLoad`).
  Future<ApiResult<(List<TeacherClassData>, List<TeacherOccurrence>)>>
  daySchedule(String? organizationId, DateTime day);

  /// Mọi phòng live đang phát (GET /livestream?status=live, đủ mọi trang).
  Future<ApiResult<List<Map<String, dynamic>>>> liveNow();
}
