import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/assignments/assignment_text.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class AssignmentItem extends StatelessWidget {
  const AssignmentItem({
    super.key,
    required this.assignment,
    required this.now,
    this.onTap,
  });

  final StudentAssignment assignment;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final status = assignment.statusAt(now);
    final color = assignmentStatusColor(cs, status);
    final subtitle = assignmentSubtitle(
      courseName: assignment.courseName,
      className: assignment.className,
      fallback: l10n.assignmentType(assignment.type),
    );

    return ListTile(
      key: Key('assignment_item_${assignment.id}'),
      contentPadding: EdgeInsets.zero,
      minVerticalPadding: AppSpacing.md,
      onTap: onTap,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          switch (status) {
            StudentAssignmentStatus.submitted => Icons.cloud_done_outlined,
            StudentAssignmentStatus.graded => Icons.task_alt_rounded,
            _ => Icons.assignment_outlined,
          },
          color: color,
          size: 21,
        ),
      ),
      title: Text(
        assignment.title,
        style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: Text(
          status == StudentAssignmentStatus.submitted
              ? '${l10n.studentAssignmentSubmittedOnWeb} · $subtitle'
              : subtitle,
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 96),
        child: Text(
          l10n.assignmentBadge(assignment, now),
          style: tt.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.end,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
