import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/assignments/assignment_text.dart';
import 'package:study/features/student/presentation/home/widgets/home_status_chip.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Dòng phẳng bài tập: icon theo trạng thái, "khoá · lớp", chip hạn/điểm.
class AssignmentItem extends StatelessWidget {
  const AssignmentItem({
    super.key,
    required this.assignment,
    required this.now,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(vertical: AppSpacing.md),
  });

  final StudentAssignment assignment;
  final DateTime now;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final status = assignment.statusAt(now);
    // Graded dùng token success thay màu cứng
    // Không có hạn nộp → màu trung tính, không tô như cảnh báo
    final color = status == StudentAssignmentStatus.graded
        ? context.tokens.success
        : status == StudentAssignmentStatus.todo && assignment.dueDate == null
        ? cs.onSurfaceVariant
        : assignmentStatusColor(cs, status);
    final subtitle = assignmentSubtitle(
      courseName: assignment.courseName,
      className: assignment.className,
      fallback: l10n.assignmentType(assignment.type),
    );

    return AppListRow(
      key: Key('assignment_item_${assignment.id}'),
      padding: padding,
      onTap: onTap,
      leading: AppIconBadge(
        switch (status) {
          StudentAssignmentStatus.submitted => Icons.cloud_done_outlined,
          StudentAssignmentStatus.graded => Icons.task_alt_rounded,
          _ => Icons.assignment_outlined,
        },
        color: color,
        background: color.withValues(alpha: 0.12),
      ),
      title: assignment.title,
      subtitle: status == StudentAssignmentStatus.submitted
          ? '${l10n.studentAssignmentSubmittedOnWeb} · $subtitle'
          : subtitle,
      trailing: HomeStatusChip(
        label: l10n.assignmentBadge(assignment, now),
        color: color,
      ),
    );
  }
}
