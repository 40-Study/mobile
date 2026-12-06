import 'package:flutter/material.dart';
import 'package:study/features/parent/data/models/parent_tone.dart';

/// Thẻ tổng quan chỉ số tiến độ học tập của con
@immutable
class ParentProgressOverviewModel {
  const ParentProgressOverviewModel({
    required this.activeCourseCount,
    required this.studyingCourseCount,
    required this.completedCourseCount,
    required this.averageProgressPercent,
    this.progressStatusText = 'Đúng lộ trình đề ra',
    this.loadedCourseCount,
  });

  final int activeCourseCount; // enrolled_courses
  final int studyingCourseCount; // enrolled - completed
  final int completedCourseCount; // completed_courses

  /// TB progress_percent các khóa (0.0-1.0); null = chưa có khóa để tính.
  /// Khác tỷ lệ hoàn thành khóa ([courseCompletionRate]).
  final double? averageProgressPercent;

  /// null → UI tự dựng mô tả theo locale từ các số liệu bên dưới.
  final String? progressStatusText;

  /// Số khóa đã tải để đếm đang học/hoàn thành; null = không cắt trang.
  final int? loadedCourseCount;

  // Bộ đếm chỉ trên phần đã tải => UI phải ghi phạm vi
  bool get isPartial =>
      loadedCourseCount != null && loadedCourseCount! < activeCourseCount;

  /// Tỷ lệ khóa đã hoàn thành (completed/enrolled); null khi chưa ghi danh.
  double? get courseCompletionRate => activeCourseCount > 0
      ? (completedCourseCount / activeCourseCount).clamp(0.0, 1.0)
      : null;
}

/// Thẻ tiến độ của một khóa học cụ thể
@immutable
class ParentCourseProgressItem {
  const ParentCourseProgressItem({
    required this.courseId,
    required this.courseName,
    required this.subjectCode,
    required this.subjectTone,
    required this.teacherName,
    required this.locationText,
    required this.statusLabel,
    required this.statusTextTone,
    required this.statusBgTone,
    this.completedSessions,
    this.totalSessions,
    required this.progressPercent,
    this.remainingSessionsText,
    this.progressNote,
    this.warningNote,
    this.certificateText,
    this.isCompleted = false,
  });

  final String courseId;
  // Rỗng khi API không trả tên; UI hiện nhãn mặc định
  final String courseName;
  final String subjectCode; // "Σ", "文A", "STEM"
  // Tông môn: badge môn + thanh tiến độ
  final ParentItemTone subjectTone;
  // Rỗng khi API không trả giảng viên; UI hiện nhãn mặc định
  final String teacherName;
  final String locationText; // "Phòng 302", "Trực tuyến Zoom", "Lab STEM A2"
  // null → UI hiện nhãn theo [isCompleted]
  final String? statusLabel; // "Đang học", "Xong"
  // Chữ + nền nhãn trạng thái (tách riêng: đang học = chữ màu môn, nền xanh)
  final ParentItemTone statusTextTone;
  final ParentItemTone statusBgTone;

  // Số buổi — null khi API khóa học không trả (chỉ có progress_percent)
  final int? completedSessions;
  final int? totalSessions;
  final double progressPercent; // 0.67
  final String? remainingSessionsText; // "Còn 4 buổi"

  final String? progressNote; // "Đúng tiến độ · Buổi tiếp theo thứ 2 (18:00)"
  final String? warningNote; // "Cần chú ý bài tập viết luận"
  final String? certificateText; // "Đã hoàn thành · Đạt chứng nhận Xuất sắc"
  final bool isCompleted;
}

/// Ghi chú từ Giáo viên chủ nhiệm ở đáy trang
@immutable
class TeacherHomeroomNote {
  const TeacherHomeroomNote({
    this.title = 'Ghi chú từ Giáo viên chủ nhiệm',
    required this.content,
  });

  final String title;
  final String content;
}

/// Toàn bộ dữ liệu của màn hình Tiến độ học tập
@immutable
class ParentProgressScreenData {
  const ParentProgressScreenData({
    required this.overview,
    required this.courses,
    this.homeroomNote,
    this.totalCourseCount,
    this.isPreview = false,
  });

  final ParentProgressOverviewModel overview;
  final List<ParentCourseProgressItem> courses;
  final TeacherHomeroomNote? homeroomNote;

  /// `total` từ API courses (có thể > courses.length nếu bị cắt trang).
  final int? totalCourseCount;

  // Dữ liệu demo, UI phải gắn nhãn
  final bool isPreview;
}
