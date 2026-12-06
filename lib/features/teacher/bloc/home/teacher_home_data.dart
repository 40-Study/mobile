import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';

part 'teacher_home_data.freezed.dart';

/// Dữ liệu tab Hôm nay của giáo viên.
@freezed
abstract class TeacherHomeData with _$TeacherHomeData {
  const factory TeacherHomeData({
    /// Buổi hôm nay (đã bỏ buổi huỷ).
    required List<TeacherOccurrence> sessions,

    /// Đơn xin vắng chờ duyệt trong phạm vi.
    required List<TeacherAbsenceRequest> pending,

    /// Phòng live đang phát trong phạm vi.
    required List<Map<String, dynamic>> lives,

    /// null = không tải được số việc bài tập.
    TeacherTodoCount? todo,
  }) = _TeacherHomeData;
}
