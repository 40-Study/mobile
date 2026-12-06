import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_rooms.dart';

part 'teacher_class_input.freezed.dart';

/// Input tạo/sửa lớp (payload BE viết tay ở [toMap]).
@freezed
abstract class TeacherClassInput with _$TeacherClassInput {
  const TeacherClassInput._();

  const factory TeacherClassInput({
    required String name,
    @Default('') String description,
    int? maxStudents,
    DateTime? startDate,
    DateTime? endDate,

    /// Người dùng đã đổi phòng (chỉ khi đó mới gửi room_id/clear_room).
    @Default(false) bool roomChanged,
    String? roomId,

    /// Chỉ gửi khi sửa lớp (draft/active/archived).
    String? status,
  }) = _TeacherClassInput;

  /// Payload BE; [creating] để không gửi clear_room khi tạo mới.
  Map<String, dynamic> toMap({required bool creating}) => {
    'name': name.trim(),
    'description': description.trim(),
    'max_students': ?maxStudents,
    if (startDate != null) 'start_date': teacherDate(startDate!),
    if (endDate != null) 'end_date': teacherDate(endDate!),
    ...teacherRoomUpdate(
      changed: roomChanged,
      roomId: roomId,
      creating: creating,
    ),
    'status': ?status,
  };
}
