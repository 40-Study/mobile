import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/assignments/assignment_text.dart';
import 'package:study/features/student/presentation/home/widgets/assignment_list.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/widgets.dart';

/// "Cần làm" ở Home: bài gấp nhất lên đầu, bài còn lại gói thành 1 dòng.
/// Hết bài chưa nộp → trạng thái trống như danh sách cũ.
class HomeTodoCard extends StatelessWidget {
  const HomeTodoCard({
    super.key,
    required this.assignments,
    required this.openCount,
    this.onOpen,
    this.onSeeAll,
    this.now,
  });

  /// Bài của Home (đã cắt theo giới hạn Home).
  final List<StudentAssignment> assignments;

  /// Tổng bài chưa nộp, không bị cắt; dùng cho "Còn N việc".
  final int openCount;
  final void Function(StudentAssignment)? onOpen;
  final VoidCallback? onSeeAll;

  /// Mốc so hạn nộp; null = DateTime.now() (test truyền cố định)
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = now ?? DateTime.now();
    // Quá hạn trước, rồi hạn gần nhất
    final open = [
      for (final a in assignments)
        if (_isOpen(a.statusAt(current))) a,
    ]..sort((a, b) => compareStudentAssignments(a, b, current));

    if (open.isEmpty) return const AssignmentList(assignments: []);

    final first = open.first;
    final status = first.statusAt(current);
    final dueToday = _isDueToday(first.dueDate, current);
    final (label, tone) = status == StudentAssignmentStatus.overdue
        ? (l10n.homeDoFirstOverdue, UrgentTaskTone.danger)
        : dueToday
        ? (l10n.homeDoFirstDueToday, UrgentTaskTone.warning)
        : (l10n.homeDoFirst, UrgentTaskTone.neutral);

    final due = first.dueDate;
    final dueText = due == null
        ? l10n.studentAssignmentNoDue
        : l10n.studentAssignmentDueAt(formatAssignmentDateTime(due));
    final course = assignmentSubtitle(
      courseName: first.courseName,
      className: first.className,
      fallback: l10n.assignmentType(first.type),
    );

    final others = [for (final a in open.skip(1)) a.title];
    final restCount = (openCount > open.length ? openCount : open.length) - 1;
    final String? rest;
    if (restCount <= 0) {
      rest = null;
    } else {
      // Bài bị cắt khỏi Home không có tên → thêm "…"
      final names = [...others, if (restCount > others.length) '…'];
      rest = l10n.homeRestTasks(restCount, names.join(', '));
    }

    return UrgentTaskCard(
      key: Key('home_todo_${first.id}'),
      label: label,
      tone: tone,
      title: first.title,
      subtitle: '$dueText · $course',
      actionLabel: l10n.homeActionDoNow,
      onAction: onOpen == null ? null : () => onOpen!(first),
      restSummary: rest,
      onRestTap: onSeeAll,
    );
  }

  static bool _isOpen(StudentAssignmentStatus status) =>
      status == StudentAssignmentStatus.todo ||
      status == StudentAssignmentStatus.overdue;

  // Theo ngày lịch giờ máy, như nhãn "Hạn hôm nay" của danh sách
  static bool _isDueToday(DateTime? due, DateTime now) {
    if (due == null) return false;
    final local = due.toLocal();
    return DateTime(
      local.year,
      local.month,
      local.day,
    ).isAtSameMomentAs(DateTime(now.year, now.month, now.day));
  }
}
