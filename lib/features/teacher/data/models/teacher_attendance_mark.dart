/// Attendance mark - trạng thái điểm danh (Có mặt · Muộn · Vắng · Có phép).
enum TeacherAttendanceMark { unmarked, present, late, absent, excused }

/// Phần thuần dữ liệu (không phụ thuộc UI); màu/tone nằm ở presentation.
extension TeacherAttendanceMarkX on TeacherAttendanceMark {
  /// Map sang enum BE (present/absent/late/excused); unmarked = chưa có bản ghi.
  String? get apiValue => switch (this) {
    TeacherAttendanceMark.unmarked => null,
    TeacherAttendanceMark.present => 'present',
    TeacherAttendanceMark.late => 'late',
    TeacherAttendanceMark.absent => 'absent',
    TeacherAttendanceMark.excused => 'excused',
  };

  static TeacherAttendanceMark fromApi(String? value) => switch (value) {
    'present' => TeacherAttendanceMark.present,
    'late' => TeacherAttendanceMark.late,
    'absent' => TeacherAttendanceMark.absent,
    'excused' => TeacherAttendanceMark.excused,
    _ => TeacherAttendanceMark.unmarked,
  };
}
