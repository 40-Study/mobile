import 'package:equatable/equatable.dart';

enum ClassLessonStatus {
  /// Buổi vừa hoàn thành hôm nay (dot xanh lá nổi bật, có nút Xem bài học)
  completedToday,

  /// Buổi đã học trước đây (dot xám đặc, có điểm quiz / video xem lại)
  completed,

  /// Buổi sắp diễn ra (dot viền rỗng)
  upcoming,

  /// Buổi đang diễn ra (API status in_progress)
  inProgress,

  /// Buổi bị hủy (API status cancelled)
  cancelled,
}

/// Điểm danh của con ở một buổi (API `attendance_status`)
enum ClassAttendanceStatus { present, absent, late, excused }

/// Dữ liệu từng buổi học trên Timeline lộ trình lớp học
class ClassLessonItem extends Equatable {
  const ClassLessonItem({
    required this.sessionNumber,
    required this.title,
    required this.timeSubtitle,
    this.quizScoreText,
    this.hasVideoRecording = false,
    this.noteText,
    required this.status,
    required this.statusLabel,
    this.canViewLesson = false,
    this.attendance,
  });

  final int sessionNumber;
  final String title;
  final String timeSubtitle;
  final String? quizScoreText;
  final bool hasVideoRecording;
  final String? noteText;
  final ClassLessonStatus status;
  final String statusLabel;
  final bool canViewLesson;
  // null = chưa điểm danh hoặc phụ huynh không có quyền xem
  final ClassAttendanceStatus? attendance;

  @override
  List<Object?> get props => [
    attendance,
    sessionNumber,
    title,
    timeSubtitle,
    quizScoreText,
    hasVideoRecording,
    noteText,
    status,
    statusLabel,
    canViewLesson,
  ];
}

/// Dữ liệu chi tiết một Lớp học của con dành cho Phụ huynh
class ParentClassDetailModel extends Equatable {
  const ParentClassDetailModel({
    required this.classId,
    required this.className,
    required this.childName,
    required this.childId,
    required this.semester,
    required this.teacherName,
    required this.teacherTitle,
    required this.teacherInitials,
    required this.scheduleFixed,
    required this.roomOrPlatform,
    required this.completedSessions,
    required this.totalSessions,
    required this.attendanceRatePercent,
    required this.averageGrade,
    required this.lessons,
    this.isPreview = false,
    this.instructorId,
    this.gradeCount = 0,
  });

  final String classId;
  final String className;
  final String childName;
  final String childId;
  final String semester;
  final String teacherName;
  final String teacherTitle;
  final String teacherInitials;
  final String scheduleFixed;
  final String roomOrPlatform;
  final int completedSessions;
  final int totalSessions;
  // null = chưa có buổi điểm danh / không có quyền xem
  final int? attendanceRatePercent;
  // Thang 10; null = chưa có điểm / không có quyền xem
  final double? averageGrade;
  final List<ClassLessonItem> lessons;

  // Dữ liệu demo, UI phải gắn nhãn
  final bool isPreview;

  // Id giảng viên thật (API teacher.instructor_id); null = chưa có
  final String? instructorId;
  final int gradeCount;

  double get progressPercent =>
      totalSessions > 0 ? completedSessions / totalSessions : 0.0;

  @override
  List<Object?> get props => [
    classId,
    className,
    childName,
    childId,
    semester,
    teacherName,
    teacherTitle,
    teacherInitials,
    scheduleFixed,
    roomOrPlatform,
    completedSessions,
    totalSessions,
    attendanceRatePercent,
    averageGrade,
    lessons,
    isPreview,
    instructorId,
    gradeCount,
  ];
}
