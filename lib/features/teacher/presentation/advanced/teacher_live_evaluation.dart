import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/live_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

(String, TeacherTone) teacherRiskLabel(AppLocalizations l10n, String risk) =>
    switch (risk) {
      'high' => (l10n.teacherEvalRiskHigh, TeacherTone.danger),
      'medium' => (l10n.teacherEvalRiskMedium, TeacherTone.warning),
      _ => (l10n.teacherEvalRiskLow, TeacherTone.success),
    };

/// Mục "Đánh giá AI" trong chi tiết buổi live đã kết thúc.
class TeacherLiveEvaluationSection extends StatelessWidget {
  const TeacherLiveEvaluationSection({
    super.key,
    required this.evaluations,
    required this.busy,
    required this.failure,
    required this.onEvaluate,
  });

  /// null = chưa chạy đánh giá trong lượt xem này.
  final List<TeacherSessionEvaluation>? evaluations;
  final bool busy;
  final Failure? failure;
  final VoidCallback onEvaluate;

  static const _preview = 4;

  void _detail(BuildContext context, TeacherSessionEvaluation e) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final (risk, tone) = teacherRiskLabel(l10n, e.riskLevel);
    Widget list(String title, List<String> items) => items.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: tt.titleSmall),
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text('• $item', style: tt.bodyMedium),
                  ),
              ],
            ),
          );
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .8,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            children: [
              Text(
                e.studentName,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Text(
                    l10n.teacherEvalScore(e.overallScore),
                    style: tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Flexible(child: TeacherStatus(risk, tone: tone)),
                ],
              ),
              if (e.notifiedParentCount > 0)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    l10n.teacherEvalParentsNotified(e.notifiedParentCount),
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              if (e.headline.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(e.headline, style: tt.titleSmall),
              ],
              if (e.summary.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(e.summary, style: tt.bodyMedium),
              ],
              list(l10n.teacherEvalStrengths, e.listOf('strengths')),
              list(l10n.teacherEvalImprove, e.listOf('areas_to_improve')),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _all(
    BuildContext context,
    List<TeacherSessionEvaluation> rows,
  ) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheet).height * .85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          children: teacherDivided(sheet, [
            for (final e in rows) _row(sheet, e),
          ]),
        ),
      ),
    ),
  );

  Widget _row(BuildContext context, TeacherSessionEvaluation e) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final (risk, tone) = teacherRiskLabel(l10n, e.riskLevel);
    return AppListRow(
      key: Key('teacher_eval_${e.id}'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      title: e.studentName,
      subtitle: e.notifiedParentCount > 0
          ? l10n.teacherEvalParentsNotified(e.notifiedParentCount)
          : null,
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${e.overallScore}',
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          Text(
            risk,
            style: tt.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: teacherToneColor(context, tone),
            ),
          ),
        ],
      ),
      onTap: () => _detail(context, e),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final rows = evaluations;
    final muted = tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant);
    if (busy) {
      return TeacherSection(
        title: l10n.teacherEvalTitle,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Row(
              children: [
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.teacherEvalRunning, style: tt.titleSmall),
                      Text(l10n.teacherEvalRunningHint, style: muted),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    if (rows == null || rows.isEmpty) {
      return TeacherSection(
        title: l10n.teacherEvalTitle,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              rows == null ? l10n.teacherEvalIntro : l10n.teacherEvalNone,
              style: muted,
            ),
          ),
          if (failure != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                teacherFailureMessage(failure!, l10n: l10n),
                style: tt.bodySmall?.copyWith(color: cs.error),
              ),
            ),
          if (rows == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.icon(
                  key: const Key('teacher_eval_run'),
                  onPressed: onEvaluate,
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: Text(l10n.teacherEvalRun),
                ),
              ),
            ),
        ],
      );
    }
    final avg =
        rows.fold<int>(0, (sum, e) => sum + e.overallScore) / rows.length;
    final high = rows.where((e) => e.riskLevel == 'high').length;
    final notified = rows.where((e) => e.notifiedParentCount > 0).length;
    return TeacherSection(
      title: l10n.teacherEvalStudents,
      actionLabel: rows.length > _preview
          ? l10n.teacherEvalSeeAll(rows.length)
          : null,
      onAction: () => _all(context, rows),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: TeacherInlineStats(
            items: [
              ('${avg.round()}', l10n.teacherEvalAvg),
              ('$high', l10n.teacherEvalHighRisk),
              ('$notified', l10n.teacherEvalNotified),
            ],
          ),
        ),
        for (final e in rows.take(_preview)) _row(context, e),
      ],
    );
  }
}
