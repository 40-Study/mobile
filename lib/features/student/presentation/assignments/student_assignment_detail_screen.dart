import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/assignments/assignment_text.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Chi tiết bài tập lớp. Học sinh nộp bài trên web nên màn này chỉ hiển thị
/// trạng thái nộp/chấm từ server, không có nút nộp.
class StudentAssignmentDetailScreen extends StatelessWidget {
  const StudentAssignmentDetailScreen({
    super.key,
    required this.assignment,
    this.now,
    this.onOpenCourse,
  });

  final StudentAssignment assignment;

  /// Mốc so hạn nộp; null = DateTime.now().
  final DateTime? now;

  /// Mở khoá học chứa bài (chỉ khi biết enrollment).
  final VoidCallback? onOpenCourse;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final current = now ?? DateTime.now();
    final status = assignment.statusAt(current);
    final color = assignmentStatusColor(cs, status);
    final due = assignment.dueDate;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentAssignmentDetailTitle)),
      body: ListView(
        padding: AppSpacing.paddingScreenAll,
        children: [
          Text(
            assignment.title,
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          AppSpacing.vGap8,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              _Chip(
                key: const Key('assignment_detail_status'),
                label: l10n.assignmentStatus(status),
                color: color,
              ),
              _Chip(
                label: l10n.assignmentType(assignment.type),
                color: cs.onSurfaceVariant,
              ),
            ],
          ),
          AppSpacing.vGap16,
          _InfoRow(
            icon: Icons.event_outlined,
            text: due == null
                ? l10n.studentAssignmentNoDue
                : l10n.studentAssignmentDueAt(formatAssignmentDateTime(due)),
          ),
          if (assignment.courseName != null)
            _InfoRow(
              icon: Icons.menu_book_outlined,
              text: assignment.courseName!,
            ),
          if (assignment.className != null)
            _InfoRow(
              key: const Key('assignment_detail_class'),
              icon: Icons.groups_outlined,
              text: assignment.className!,
            ),
          AppSpacing.vGap16,
          _StatusCard(
            assignment: assignment,
            status: status,
            color: color,
            now: current,
          ),
          AppSpacing.vGap24,
          Text(
            l10n.studentAssignmentDescription,
            style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          AppSpacing.vGap8,
          SelectableText(
            assignment.description ?? l10n.studentAssignmentNoDescription,
            style: tt.bodyMedium?.copyWith(
              color: assignment.description == null
                  ? cs.onSurfaceVariant
                  : null,
            ),
          ),
          if (onOpenCourse != null) ...[
            AppSpacing.vGap24,
            OutlinedButton.icon(
              key: const Key('assignment_detail_open_course'),
              onPressed: onOpenCourse,
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(l10n.studentAssignmentOpenCourse),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.assignment,
    required this.status,
    required this.color,
    required this.now,
  });

  final StudentAssignment assignment;
  final StudentAssignmentStatus status;
  final Color color;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final sub = assignment.submission;
    final submittedAt = sub?.submittedAt;

    final lines = <String>[
      switch (status) {
        StudentAssignmentStatus.graded || StudentAssignmentStatus.submitted =>
          submittedAt == null
              ? l10n.studentAssignmentSubmittedOnWeb
              : l10n.studentAssignmentSubmittedAt(
                  formatAssignmentDateTime(submittedAt),
                ),
        StudentAssignmentStatus.todo ||
        StudentAssignmentStatus.overdue => l10n.studentAssignmentSubmitOnWeb,
      },
      if (status == StudentAssignmentStatus.submitted)
        l10n.studentAssignmentWaitingGrade,
      if (status == StudentAssignmentStatus.graded)
        sub?.score != null && sub?.maxScore != null
            ? l10n.studentAssignmentScore(
                formatAssignmentScore(sub!.score!),
                formatAssignmentScore(sub.maxScore!),
              )
            : l10n.studentAssignmentGradedMessage,
      if (status == StudentAssignmentStatus.overdue)
        assignment.acceptsLateAt(now)
            ? l10n.studentAssignmentLateAllowed
            : l10n.studentAssignmentLateClosed,
    ];

    return Container(
      key: const Key('assignment_detail_status_card'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(switch (status) {
            StudentAssignmentStatus.graded => Icons.task_alt_rounded,
            StudentAssignmentStatus.submitted => Icons.cloud_done_outlined,
            _ => Icons.info_outline_rounded,
          }, color: color),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, line) in lines.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 4),
                    child: Text(
                      line,
                      style: i == 0
                          ? tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600)
                          : tt.bodyMedium,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Icon(icon, size: 18, color: cs.onSurfaceVariant),
          AppSpacing.hGap8,
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
