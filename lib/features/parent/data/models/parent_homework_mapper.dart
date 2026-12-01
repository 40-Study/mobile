import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/data/models/parent_homework_model.dart';

/// Map response `/parent/children/:id/assignments` sang model UI.
/// Rule trạng thái khớp web `childAssignmentState`
/// và backend `buildChildAssignmentDto`.
class ParentHomeworkMapper {
  const ParentHomeworkMapper._();

  static const Duration urgentWindow = Duration(hours: 24);

  static final DateFormat _dateTimeFormat = DateFormat('HH:mm dd/MM/yyyy');
  static final DateFormat _shortDateFormat = DateFormat('dd/MM');

  static const _red = Color(0xFFDC2626);
  static const _redBg = Color(0xFFFEE2E2);
  static const _green = Color(0xFF15803D);
  static const _greenBg = Color(0xFFDCFCE7);
  static const _blue = Color(0xFF2563EB);
  static const _blueBg = Color(0xFFEFF6FF);
  static const _grey = Color(0xFF475569);
  static const _greyBg = Color(0xFFF1F5F9);

  static ParentHomeworkItem fromAssignmentJson(
    Map<String, dynamic> json, {
    required DateTime now,
  }) {
    final rawStatus = json['status']?.toString();
    final submissionCount = _toInt(json['submission_count']) ?? 0;
    final bestVerdict = json['best_verdict']?.toString();
    final dueDate = _parseDate(json['due_date']);
    final className = _nonEmpty(json['class_name']);

    final status = _resolveStatus(
      rawStatus: rawStatus,
      submissionCount: submissionCount,
      dueDate: dueDate,
      now: now,
    );
    final statusLabel = _statusLabel(status, bestVerdict);
    final needsChildAction =
        status == ParentHomeworkStatus.notStarted ||
        (status == ParentHomeworkStatus.inProgress &&
            _isUnfinishedVerdict(bestVerdict));
    // Gấp chỉ khi con còn phải làm và hạn thật nằm trong 24h tới
    final isUrgent =
        needsChildAction &&
        dueDate != null &&
        !dueDate.isBefore(now) &&
        dueDate.difference(now) <= urgentWindow;

    final tag = _dueTag(status, dueDate, now, isUrgent: isUrgent);

    return ParentHomeworkItem(
      id: json['id']?.toString() ?? '',
      // Rỗng → UI hiện nhãn "chưa có tiêu đề" theo locale
      title: _nonEmpty(json['title']) ?? '',
      subjectCode: className != null ? className[0].toUpperCase() : 'BT',
      subjectName: className,
      teacherName: null,
      dueTag: tag.tag,
      dueTagTextColor: tag.text,
      dueTagBgColor: tag.bg,
      timeRemaining: _time(status, dueDate, now),
      status: status,
      statusLabelKind: statusLabel,
      isUrgent: isUrgent,
      dueDate: dueDate,
      submissionCount: submissionCount,
      lastSubmittedAt: _parseDate(json['last_submitted_at']),
      testCasesPassed: _toInt(json['test_cases_passed']),
      totalTestCases: _toInt(json['total_test_cases']),
    );
  }

  /// Dựng detail chỉ từ field thật của item danh sách.
  static ParentHomeworkDetailModel detailFromItem(ParentHomeworkItem item) {
    return ParentHomeworkDetailModel(
      id: item.id,
      title: item.title,
      subjectName: item.subjectName,
      teacherName: item.teacherName,
      dueDate: item.dueDate,
      timeRemainingText: item.timeRemainingText,
      timeRemaining: item.timeRemaining,
      status: item.status,
      statusLabel: item.statusLabel ?? item.dueTagLabel,
      statusLabelKind: item.statusLabelKind,
      dueTag: item.dueTag,
      description: null,
      lastSubmittedAt: item.lastSubmittedAt,
      isPreview: item.isPreview,
      submissionCount: item.submissionCount,
      testCasesPassed: item.testCasesPassed,
      totalTestCases: item.totalTestCases,
    );
  }

  static String formatDateTime(DateTime value) =>
      _dateTimeFormat.format(value.toLocal());

  static String formatShortDate(DateTime value) =>
      _shortDateFormat.format(value.toLocal());

  static ParentHomeworkStatus _resolveStatus({
    required String? rawStatus,
    required int submissionCount,
    required DateTime? dueDate,
    required DateTime now,
  }) {
    if (rawStatus == 'completed') return ParentHomeworkStatus.completed;
    // Đã nộp thì không bao giờ là quá hạn (giống web)
    if (submissionCount > 0 || rawStatus == 'in_progress') {
      return ParentHomeworkStatus.inProgress;
    }
    if (rawStatus == 'overdue' || (dueDate != null && dueDate.isBefore(now))) {
      return ParentHomeworkStatus.overdue;
    }
    return ParentHomeworkStatus.notStarted;
  }

  static bool _isUnfinishedVerdict(String? verdict) =>
      verdict != null && verdict.isNotEmpty && verdict != 'pending';

  static ParentHomeworkStatusLabel _statusLabel(
    ParentHomeworkStatus status,
    String? verdict,
  ) {
    switch (status) {
      case ParentHomeworkStatus.completed:
        return ParentHomeworkStatusLabel.completed;
      case ParentHomeworkStatus.inProgress:
        if (verdict == null || verdict.isEmpty || verdict == 'pending') {
          return ParentHomeworkStatusLabel.awaitingGrade;
        }
        return verdict == 'system_error'
            ? ParentHomeworkStatusLabel.gradingError
            : ParentHomeworkStatusLabel.notPassed;
      case ParentHomeworkStatus.overdue:
        return ParentHomeworkStatusLabel.overdueNotSubmitted;
      case ParentHomeworkStatus.notStarted:
      case ParentHomeworkStatus.urgent:
      case ParentHomeworkStatus.submitted:
      case ParentHomeworkStatus.graded:
        return ParentHomeworkStatusLabel.notSubmitted;
    }
  }

  static ({ParentHomeworkDueTag tag, Color text, Color bg}) _dueTag(
    ParentHomeworkStatus status,
    DateTime? due,
    DateTime now, {
    required bool isUrgent,
  }) {
    if (status == ParentHomeworkStatus.completed) {
      return (tag: ParentHomeworkDueTag.completed, text: _green, bg: _greenBg);
    }
    if (status == ParentHomeworkStatus.overdue) {
      return (tag: ParentHomeworkDueTag.overdue, text: _red, bg: _redBg);
    }
    if (isUrgent) {
      return (tag: ParentHomeworkDueTag.urgent, text: _red, bg: _redBg);
    }
    if (due == null) {
      return (tag: ParentHomeworkDueTag.noDue, text: _grey, bg: _greyBg);
    }
    if (due.isBefore(now)) {
      return (tag: ParentHomeworkDueTag.expired, text: _grey, bg: _greyBg);
    }
    return (tag: ParentHomeworkDueTag.dueOn, text: _blue, bg: _blueBg);
  }

  static ParentHomeworkTime _time(
    ParentHomeworkStatus status,
    DateTime? due,
    DateTime now,
  ) {
    if (due == null)
      return const ParentHomeworkTime(ParentHomeworkTimeKind.noDue);
    if (status == ParentHomeworkStatus.completed) {
      return const ParentHomeworkTime(ParentHomeworkTimeKind.dueAt);
    }
    if (due.isBefore(now)) {
      if (status != ParentHomeworkStatus.overdue) {
        return const ParentHomeworkTime(ParentHomeworkTimeKind.expiredAt);
      }
      final days = now.difference(due).inDays;
      return days >= 1
          ? ParentHomeworkTime(ParentHomeworkTimeKind.overdueDays, days)
          : const ParentHomeworkTime(ParentHomeworkTimeKind.overdueUnderOneDay);
    }
    final left = due.difference(now);
    if (left.inHours < 1) {
      return const ParentHomeworkTime(ParentHomeworkTimeKind.underOneHour);
    }
    if (left.inHours < 24) {
      return ParentHomeworkTime(ParentHomeworkTimeKind.hoursLeft, left.inHours);
    }
    return ParentHomeworkTime(ParentHomeworkTimeKind.daysLeft, left.inDays);
  }

  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString());
  }

  static int? _toInt(dynamic raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString() ?? '');
  }

  static String? _nonEmpty(dynamic raw) {
    final value = raw?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }
}
