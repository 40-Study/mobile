import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/data/assignment_extension/assignment_extension_repository.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/assignments/assignment_text.dart';
import 'package:study/features/student/presentation/assignments/student_extension_cubit.dart';
import 'package:study/features/student/presentation/assignments/student_extension_sheet.dart';
import 'package:study/features/student/presentation/code_editor/open_code_editor.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Chi tiết bài tập lớp. Bài code làm ngay trên app (editor); bài khác
/// (tự luận, trắc nghiệm) vẫn nộp trên web nên chỉ hiển thị trạng thái.
/// Bài có hạn mà chưa nộp: xin gia hạn + xem trạng thái đơn (wireframe g1-ext).
class StudentAssignmentDetailScreen extends StatelessWidget {
  const StudentAssignmentDetailScreen({
    super.key,
    required this.assignment,
    this.now,
    this.onOpenCourse,
    this.extensionRepository,
  });

  final StudentAssignment assignment;

  /// Mốc so hạn nộp; null = DateTime.now().
  final DateTime? now;

  /// Mở khoá học chứa bài (chỉ khi biết enrollment).
  final VoidCallback? onOpenCourse;

  /// null = dựng từ DI; DI chưa có Dio thì ẩn phần gia hạn.
  final AssignmentExtensionRepository? extensionRepository;

  /// Hạn gốc server dùng để so đơn gia hạn.
  DateTime? get _baseDue => assignment.endTime ?? assignment.dueDate;

  @override
  Widget build(BuildContext context) {
    final current = now ?? DateTime.now();
    final base = _baseDue;
    // Chưa nộp, có hạn, còn trong cửa sổ 30 ngày → mới cần biết đơn gia hạn
    final repo =
        assignment.submission == null &&
            base != null &&
            extensionWindowOpen(base, current)
        ? extensionRepository ?? assignmentExtensionRepositoryOrNull()
        : null;
    if (repo == null) return _scaffold(context, current, null);
    return BlocProvider(
      create: (_) => StudentExtensionCubit(repo, assignment.id)..load(),
      child: BlocBuilder<StudentExtensionCubit, StudentExtensionState>(
        builder: (context, ext) => _scaffold(context, current, ext),
      ),
    );
  }

  Widget _scaffold(
    BuildContext context,
    DateTime current,
    StudentExtensionState? ext,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final latest = ext?.latest;
    final approvedUntil = latest?.status == ExtensionRequestStatus.approved
        ? latest?.approvedUntil
        : null;
    final effective = approvedUntil != null
        ? assignment.withEffectiveDeadline(approvedUntil)
        : assignment;
    final status = effective.statusAt(current);
    final color = assignmentStatusColor(cs, status);
    final due = effective.dueDate;
    final extended = effective.hasExtension;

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
                label: effective.closedForSubmissionsAt(current)
                    ? l10n.teacherAssignmentsClosed
                    : l10n.assignmentStatus(status),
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
            trailing: extended && due != null
                ? _Chip(
                    key: const Key('assignment_detail_extended'),
                    label: l10n.studentExtensionExtendedChip,
                    color: context.tokens.success,
                  )
                : null,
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
          if (latest != null) _ExtensionStatusRow(request: latest),
          AppSpacing.vGap16,
          _StatusCard(
            assignment: effective,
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
      bottomNavigationBar: _footer(context, effective, current, ext),
    );
  }

  Future<void> _requestExtension(BuildContext context) async {
    final base = _baseDue;
    if (base == null) return;
    final sent = await showStudentExtensionSheet(
      context,
      cubit: context.read<StudentExtensionCubit>(),
      due: base,
      now: now,
    );
    if (sent != true || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.studentExtensionSent),
        ),
      );
  }

  Widget? _footer(
    BuildContext context,
    StudentAssignment assignment,
    DateTime now,
    StudentExtensionState? ext,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final code = assignment.isCode;
    // Quá hạn mà hết cửa sổ nộp muộn → server từ chối, ẩn "Làm bài"
    final canWork = code && assignment.acceptsSubmissionAt(now);
    final buttons = <Widget>[
      if (ext != null && ext.canRequest)
        AppButton(
          key: const Key('assignment_detail_request_extension'),
          label: l10n.studentExtensionRequestButton,
          variant: AppButtonVariant.secondary,
          onPressed: () => _requestExtension(context),
        ),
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
            if (picked == null || !context.mounted || !canWork) return;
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
      if (assignment.closedForSubmissionsAt(now)) l10n.teacherManageErrClosed,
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
  const _InfoRow({
    super.key,
    required this.icon,
    required this.text,
    this.trailing,
  });

  final IconData icon;
  final String text;
  final Widget? trailing;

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
              if (trailing != null) ...[AppSpacing.hGap8, trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Trạng thái đơn gia hạn mới nhất: dòng phẳng có icon màu, không thẻ.
class _ExtensionStatusRow extends StatelessWidget {
  const _ExtensionStatusRow({required this.request});

  final StudentExtensionRequest request;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    String fmt(DateTime? t) => t == null ? '' : formatAssignmentDateTime(t);
    final note = request.reviewNote;
    final (icon, color, title, detail) = switch (request.status) {
      ExtensionRequestStatus.pending => (
        Icons.schedule_rounded,
        cs.tertiary,
        l10n.studentExtensionPendingTitle,
        l10n.studentExtensionPendingDetail(
          fmt(request.requestedUntil),
          fmt(request.createdAt),
        ),
      ),
      ExtensionRequestStatus.approved => (
        Icons.check_circle_outline_rounded,
        context.tokens.success,
        l10n.studentExtensionApprovedTitle,
        [
          l10n.studentExtensionApprovedDetail(
            fmt(request.approvedUntil ?? request.requestedUntil),
          ),
          ?note,
        ].join(' · '),
      ),
      ExtensionRequestStatus.rejected => (
        Icons.info_outline_rounded,
        cs.error,
        l10n.studentExtensionRejectedTitle,
        note == null
            ? l10n.studentExtensionRejectedNoNote
            : l10n.studentExtensionRejectedNote(note),
      ),
    };
    return DecoratedBox(
      key: const Key('assignment_detail_extension_status'),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            AppSpacing.hGap12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: tt.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  AppSpacing.vGap4,
                  Text(
                    detail,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
