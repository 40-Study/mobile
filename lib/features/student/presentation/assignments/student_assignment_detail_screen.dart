import 'package:flutter/material.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/assignments/assignment_text.dart';
import 'package:study/features/student/presentation/code_editor/open_code_editor.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Chi tiết bài tập lớp. Bài code làm ngay trên app (editor); bài khác
/// (tự luận, trắc nghiệm) vẫn nộp trên web nên chỉ hiển thị trạng thái.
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
      backgroundColor: context.surfaceBg,
      appBar: AppBar(title: Text(l10n.studentAssignmentDetailTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        children: [
          // Đầu màn: tên bài + chip trạng thái/loại
          Text(
            assignment.title,
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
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
          AppSpacing.vGap12,
          // Hạn nộp · khoá · lớp thành dòng phẳng kẻ mảnh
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
          Semantics(
            header: true,
            child: Text(
              l10n.studentAssignmentDescription,
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          AppSpacing.vGap8,
          SelectableText(
            assignment.description ?? l10n.studentAssignmentNoDescription,
            style: tt.bodyMedium?.copyWith(
              height: 1.55,
              color: assignment.description == null
                  ? cs.onSurfaceVariant
                  : null,
            ),
          ),
        ],
      ),
      // "Làm bài" (bài code) + "Mở khoá học" dính đáy
      bottomNavigationBar: _footer(context, status, current),
    );
  }

  Widget? _footer(
    BuildContext context,
    StudentAssignmentStatus status,
    DateTime now,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final code = assignment.isCode;
    // Quá hạn mà hết cửa sổ nộp muộn → server từ chối, ẩn "Làm bài"
    final canWork =
        code &&
        (status != StudentAssignmentStatus.overdue ||
            assignment.acceptsLateAt(now));
    final buttons = <Widget>[
      if (canWork)
        AppButton(
          key: const Key('assignment_detail_solve'),
          label: l10n.studentCodeStartWork,
          icon: Icons.code_rounded,
          onPressed: () => openAssignmentCodeEditor(context, assignment),
        ),
      if (code && assignment.submission != null)
        AppButton(
          key: const Key('assignment_detail_history'),
          label: l10n.studentCodeHistoryTitle,
          variant: AppButtonVariant.secondary,
          onPressed: () async {
            final picked = await openSubmissionHistory(
              context,
              assignmentId: assignment.id,
            );
            if (picked == null || !context.mounted) return;
            await openAssignmentCodeEditor(
              context,
              assignment,
              initialSubmission: picked,
            );
          },
        ),
      if (onOpenCourse != null)
        AppButton(
          key: const Key('assignment_detail_open_course'),
          label: l10n.studentAssignmentOpenCourse,
          onPressed: onOpenCourse,
          icon: Icons.open_in_new_rounded,
          variant: AppButtonVariant.secondary,
        ),
    ];
    if (buttons.isEmpty) return null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, b) in buttons.indexed) ...[
                if (i > 0) AppSpacing.vGap8,
                b,
              ],
            ],
          ),
        ),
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
        // Bài code nộp trên app → bỏ chữ "trên web"
        StudentAssignmentStatus.graded || StudentAssignmentStatus.submitted
            when assignment.isCode =>
          submittedAt == null
              ? l10n.studentCodeAssignmentNotSubmitted
              : l10n.studentCodeAssignmentSubmittedAt(
                  formatAssignmentDateTime(submittedAt),
                ),
        StudentAssignmentStatus.todo || StudentAssignmentStatus.overdue
            when assignment.isCode =>
          l10n.studentCodeAssignmentNotSubmitted,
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
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: AppRadius.borderLg,
        border: BorderDirectional(start: BorderSide(color: color, width: 3)),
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
                    padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.xs),
                    child: Text(
                      line,
                      style: i == 0
                          ? tt.bodyMedium?.copyWith(fontWeight: FontWeight.w700)
                          : tt.bodyMedium?.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: AppRadius.borderFull,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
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
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              Icon(icon, size: 18, color: cs.onSurfaceVariant),
              AppSpacing.hGap12,
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
