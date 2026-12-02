import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/home/widgets/assignment_item.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Danh sách bài tập ở Home: dòng phẳng kẻ mảnh, không bọc card.
class AssignmentList extends StatelessWidget {
  const AssignmentList({
    super.key,
    required this.assignments,
    this.onItemTap,
    this.now,
  });

  final List<StudentAssignment> assignments;
  final void Function(StudentAssignment)? onItemTap;

  /// Mốc so hạn nộp; null = DateTime.now() (test truyền cố định)
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = now ?? DateTime.now();
    final success = context.tokens.success;

    if (assignments.isEmpty) {
      return AppListRow(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        leading: AppIconBadge(
          Icons.task_alt_rounded,
          color: success,
          background: success.withValues(alpha: 0.12),
        ),
        title: l10n.studentAssignmentsEmptyHomeTitle,
        subtitle: l10n.studentAssignmentsEmptyHomeMessage,
      );
    }

    // Material cho ink splash của dòng
    return Material(
      type: MaterialType.transparency,
      child: AppRowGroup(
        surface: false,
        indent: 0,
        children: [
          for (final assignment in assignments)
            AssignmentItem(
              assignment: assignment,
              now: current,
              onTap: () => onItemTap?.call(assignment),
            ),
        ],
      ),
    );
  }
}
