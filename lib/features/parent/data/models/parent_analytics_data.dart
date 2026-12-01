import 'package:flutter/material.dart';

/// Model phân tích học tập cho Learning Analytics card.
/// Field nullable = backend chưa có nguồn, UI hiện "chưa có dữ liệu".
class ParentAnalyticsData {
  const ParentAnalyticsData({
    this.childId,
    required this.childName,
    this.className,
    this.reportLabel,
    this.subjectName,
    this.progressPercent,
    this.averageScore,
    this.weeklyTrend = const [],
    this.insightText,
    this.insightHighlight,
    this.childBadgeColor,
    this.gradedClassCount,
    this.classGrades = const [],
    this.isPreview = false,
  });

  final String? childId;
  final Color? childBadgeColor;

  final String childName;
  final String? className;

  /// Nhãn nguồn số liệu (preview); null → UI dựng từ [gradedClassCount]
  /// hoặc [classGrades] theo locale.
  final String? reportLabel;
  final String? subjectName;

  /// Xu hướng tiến bộ (%) — null khi backend chưa có nguồn.
  final int? progressPercent;

  /// Điểm tổng kết TB (final_grades); null = chưa có, 0.0 là hợp lệ.
  final double? averageScore;

  /// Mini chart (0.0 - 1.0) — rỗng khi chưa có nguồn.
  final List<double> weeklyTrend;

  /// Nhận xét tự động — null khi chưa có nguồn.
  final String? insightText;

  /// Phần text được highlight đậm trong insight.
  final String? insightHighlight;

  /// Số lớp có điểm tổng kết dùng để tính [averageScore].
  final int? gradedClassCount;

  /// Điểm đã chấm theo lớp (từ `grades`), mỗi lớp kèm thang điểm.
  final List<ParentClassGrade> classGrades;

  // Dữ liệu demo, UI phải gắn nhãn
  final bool isPreview;
}

/// Điểm TB các bài đã chấm của một lớp, hiển thị dạng score/maxScore.
class ParentClassGrade {
  const ParentClassGrade({
    required this.className,
    required this.score,
    required this.maxScore,
    required this.gradeCount,
  });

  // Rỗng khi API không trả tên lớp; UI hiện nhãn mặc định
  final String className;
  final double score;

  /// Thang điểm; các bài khác thang => quy về 100 (phần trăm).
  final double maxScore;
  final int gradeCount;
}
