import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/learning_palette.dart';

/// Map model bài tập → chuỗi l10n dùng chung cho Home, danh sách và chi tiết.
extension StudentAssignmentText on AppLocalizations {
  String assignmentStatus(StudentAssignmentStatus status) => switch (status) {
    StudentAssignmentStatus.todo => studentAssignmentStatusTodo,
    StudentAssignmentStatus.overdue => studentAssignmentStatusOverdue,
    StudentAssignmentStatus.submitted => studentAssignmentStatusSubmitted,
    StudentAssignmentStatus.graded => studentAssignmentStatusGraded,
  };

  String assignmentType(String type) => switch (type) {
    'project' => studentAssignmentTypeProject,
    'live_coding' => studentAssignmentTypeLiveCoding,
    _ => studentAssignmentTypeHomework,
  };

  /// Nhãn ngắn bên phải item: hạn / chờ chấm / điểm.
  String assignmentBadge(StudentAssignment a, DateTime now) {
    switch (a.statusAt(now)) {
      case StudentAssignmentStatus.graded:
        final sub = a.submission!;
        return sub.score != null && sub.maxScore != null
            ? studentAssignmentScore(
                formatAssignmentScore(sub.score!),
                formatAssignmentScore(sub.maxScore!),
              )
            : studentAssignmentStatusGraded;
      case StudentAssignmentStatus.submitted:
        return studentAssignmentAwaitingGrade;
      case StudentAssignmentStatus.overdue:
        return studentAssignmentStatusOverdue;
      case StudentAssignmentStatus.todo:
        final due = a.dueDate;
        if (due == null) return studentAssignmentNoDue;
        final days = _calendarDaysBetween(now, due);
        return days <= 0
            ? studentAssignmentDueToday
            : studentAssignmentDaysLeft(days);
    }
  }
}

// Đếm theo ngày lịch (giờ máy), không theo 24h
int _calendarDaysBetween(DateTime from, DateTime to) {
  final a = DateTime(from.year, from.month, from.day);
  final local = to.toLocal();
  final b = DateTime(local.year, local.month, local.day);
  return b.difference(a).inDays;
}

String formatAssignmentScore(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toString();

String formatAssignmentDateTime(DateTime value) =>
    DateFormat('HH:mm dd/MM/yyyy').format(value.toLocal());

Color assignmentStatusColor(ColorScheme cs, StudentAssignmentStatus status) =>
    switch (status) {
      StudentAssignmentStatus.overdue => cs.error,
      StudentAssignmentStatus.todo => cs.tertiary,
      StudentAssignmentStatus.submitted => cs.primary,
      StudentAssignmentStatus.graded =>
        (cs.brightness == Brightness.dark
                ? LearningPalette.dark
                : LearningPalette.light)
            .success,
    };

/// Dòng phụ item bài tập: "khoá · lớp"; thiếu cả hai → [fallback].
String assignmentSubtitle({
  String? courseName,
  String? className,
  required String fallback,
}) {
  final parts = [?courseName, ?className];
  return parts.isEmpty ? fallback : parts.join(' · ');
}
