import 'package:flutter/material.dart';

/// Trạng thái của bài tập về nhà
enum ParentHomeworkStatus {
  notStarted, // API not_started: chưa nộp, chưa quá hạn
  urgent, // Preview only: cần nộp gấp trong ngày
  inProgress, // API in_progress: đã nộp nhưng chưa đạt/chờ chấm
  submitted, // Đã nộp, chờ chấm
  completed, // API completed: có bài nộp được chấp nhận
  graded, // Preview only: đã chấm điểm
  overdue, // Quá hạn, chưa nộp
}

/// Nhãn trạng thái bài tập từ API; UI map sang chuỗi l10n.
enum ParentHomeworkStatusLabel {
  completed,
  awaitingGrade,
  gradingError,
  notPassed,
  overdueNotSubmitted,
  notSubmitted,
}

/// Tag hạn nộp bài tập từ API; UI map sang chuỗi l10n.
enum ParentHomeworkDueTag { completed, overdue, urgent, noDue, expired, dueOn }

/// Loại mô tả thời gian còn lại / quá hạn của bài tập từ API.
enum ParentHomeworkTimeKind {
  noDue,
  dueAt,
  expiredAt,
  overdueDays,
  overdueUnderOneDay,
  underOneHour,
  hoursLeft,
  daysLeft,
}

/// Thời gian còn lại đã tính sẵn theo `now`; [value] là số giờ/ngày.
@immutable
class ParentHomeworkTime {
  const ParentHomeworkTime(this.kind, [this.value = 0]);

  final ParentHomeworkTimeKind kind;
  final int value;

  @override
  bool operator ==(Object other) =>
      other is ParentHomeworkTime && other.kind == kind && other.value == value;

  @override
  int get hashCode => Object.hash(kind, value);

  @override
  String toString() => 'ParentHomeworkTime($kind, $value)';
}

/// Item bài tập về nhà hiển thị trong danh sách
@immutable
class ParentHomeworkItem {
  const ParentHomeworkItem({
    required this.id,
    required this.title,
    required this.subjectCode,
    required this.subjectName,
    required this.teacherName,
    this.dueTagLabel,
    this.dueTag,
    required this.dueTagTextColor,
    required this.dueTagBgColor,
    this.timeRemainingText,
    this.timeRemaining,
    required this.status,
    this.statusLabel,
    this.statusLabelKind,
    this.scoreText,
    this.gradeLabel,
    this.isUrgent = false,
    this.isPreview = false,
    this.dueDate,
    this.submissionCount,
    this.lastSubmittedAt,
    this.testCasesPassed,
    this.totalTestCases,
  });

  final String id;
  // Rỗng khi API không trả title; UI hiện nhãn mặc định
  final String title;
  final String subjectCode; // "Σ", "En", "Sc"
  // null khi API không trả class_name
  final String? subjectName;
  // null khi API không có giáo viên, không tự bịa
  final String? teacherName;
  // Text sẵn chỉ cho dữ liệu preview; item API dùng [dueTag]
  final String? dueTagLabel;
  final ParentHomeworkDueTag? dueTag;
  final Color dueTagTextColor;
  final Color dueTagBgColor;
  // Text sẵn chỉ cho dữ liệu preview; item API dùng [timeRemaining]
  final String? timeRemainingText;
  final ParentHomeworkTime? timeRemaining;
  final ParentHomeworkStatus status;
  final String? statusLabel;
  final ParentHomeworkStatusLabel? statusLabelKind;
  final String? scoreText;
  final String? gradeLabel;
  final bool isUrgent;
  // Dữ liệu demo, UI phải gắn nhãn
  final bool isPreview;
  final DateTime? dueDate;
  final int? submissionCount;
  final DateTime? lastSubmittedAt;
  final int? testCasesPassed;
  final int? totalTestCases;
}

/// Danh sách bài tập kèm trạng thái tải đủ hay bị cắt trang
@immutable
class ParentHomeworkListData {
  const ParentHomeworkListData({
    required this.items,
    required this.totalCount,
    this.isComplete = true,
  });

  final List<ParentHomeworkItem> items;

  /// `total` server báo; có thể > items.length khi chạm cap trang.
  final int totalCount;

  // false => UI phải báo danh sách chưa đủ, không coi là toàn bộ
  final bool isComplete;
}

/// Dòng bài tập đã được chấm hiển thị trong khối kết quả tuần gần nhất
@immutable
class RecentGradedItem {
  const RecentGradedItem({
    required this.id,
    required this.title,
    required this.gradedDateText,
    required this.score,
    required this.iconData,
    required this.iconColor,
    required this.iconBgColor,
  });

  final String id;
  final String title;
  final String gradedDateText;
  final double score;
  final IconData iconData;
  final Color iconColor;
  final Color iconBgColor;
}

/// Báo cáo tóm tắt kết quả bài tập đã chấm tuần gần nhất (Empty State)
@immutable
class ParentGradedSummaryModel {
  const ParentGradedSummaryModel({
    required this.submissionRatio,
    required this.assessmentLabel,
    this.ratingBadge = 'Xuất sắc',
    required this.averageScore,
    this.maxScore = 10.0,
    required this.recentGradedItems,
  });

  final String submissionRatio; // "3/3 bài nộp"
  final String assessmentLabel; // "Tất cả đều đạt loại Giỏi"
  final String ratingBadge; // "Xuất sắc"
  final double averageScore; // 8.8
  final double maxScore; // 10.0
  final List<RecentGradedItem> recentGradedItems;
}

/// Chi tiết bài tập về nhà dành cho phụ huynh (View-only)
@immutable
class ParentHomeworkDetailModel {
  const ParentHomeworkDetailModel({
    required this.id,
    required this.title,
    required this.subjectName,
    required this.teacherName,
    this.dueDateText,
    this.dueDate,
    this.timeRemainingText,
    this.timeRemaining,
    required this.status,
    this.statusLabel,
    this.statusLabelKind,
    this.dueTag,
    required this.description,
    this.attachments = const [],
    this.studentSubmissionNote,
    this.submittedFiles = const [],
    this.submittedAtText,
    this.lastSubmittedAt,
    this.teacherFeedback,
    this.score,
    this.maxScore = 10.0,
    this.isPreview = false,
    this.submissionCount,
    this.testCasesText,
    this.testCasesPassed,
    this.totalTestCases,
    this.hasSubmission = false,
  });

  final String id;
  final String title;
  final String? subjectName;
  final String? teacherName;
  // Các field *Text chỉ có ở dữ liệu preview; detail API dùng field thô
  final String? dueDateText;
  final DateTime? dueDate;
  final String? timeRemainingText;
  final ParentHomeworkTime? timeRemaining;
  final ParentHomeworkStatus status;
  final String? statusLabel;
  final ParentHomeworkStatusLabel? statusLabelKind;
  final ParentHomeworkDueTag? dueTag;
  // null khi API parent chưa trả đề bài
  final String? description;
  final List<String> attachments;

  // Dữ liệu bài làm của học sinh
  final String? studentSubmissionNote;
  final List<String> submittedFiles;
  final String? submittedAtText;
  final DateTime? lastSubmittedAt;

  // Lời phê và điểm của giáo viên
  final String? teacherFeedback;
  final double? score;
  final double maxScore;

  final bool isPreview;
  final int? submissionCount;
  final String? testCasesText;
  final int? testCasesPassed;
  final int? totalTestCases;
  // Detail API có bài nộp mới nhất (không có số lần nộp)
  final bool hasSubmission;
}
