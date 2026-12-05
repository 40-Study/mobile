import 'package:flutter/material.dart';
import 'package:study/features/student/data/submissions/code_languages.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_text.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Chi tiết một lượt nộp bài tập trong bài học (chỉ đọc). "Mở lại code này
/// trong editor" pop trả về [result].
class LessonSubmissionDetailScreen extends StatelessWidget {
  const LessonSubmissionDetailScreen({super.key, required this.result});

  final CodeJudgeResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final r = result;
    final at = r.createdAt;
    final graded = r.verdict.isFinal && r.total > 0;
    final verdict = l10n.codeVerdict(r.verdict);
    final usage = [
      if (r.timeMs > 0) '${r.timeMs} ms',
      if (r.memoryKb > 0) _memory(r.memoryKb),
    ].join(' · ');
    final code = r.code ?? '';
    return Scaffold(
      backgroundColor: context.surfaceBg,
      appBar: AppBar(
        title: Text(
          at == null
              ? l10n.studentCodeHistoryTitle
              : l10n.studentCodeHistoryItemTitle(formatCodeClock(at)),
        ),
      ),
      body: ListView(
        key: const Key('lesson_submission_detail'),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          _KvRow(
            label: l10n.lessonCodeHistoryResult,
            value: graded
                ? l10n.lessonCodeHistoryResultValue(
                    verdict,
                    r.passed,
                    r.total,
                    r.score,
                  )
                : verdict,
            valueColor: codeVerdictColor(context, r.verdict),
          ),
          if (usage.isNotEmpty)
            _KvRow(label: l10n.lessonCodeHistoryRunTime, value: usage),
          _KvRow(
            label: l10n.lessonCodeHistorySubmittedAt,
            value: [
              if (at != null) formatCodeDateTime(at),
              codeLanguageLabel(r.language),
            ].join(' · '),
          ),
          if (r.errorMessage != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CodeLabel(l10n.lessonCodeHistoryError),
                  CodeMonoBlock(r.errorMessage!, error: true),
                ],
              ),
            ),
          Container(
            margin: const EdgeInsets.only(top: AppSpacing.md),
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            color: cs.surfaceContainerHighest,
            child: SelectableText(
              code,
              key: const Key('lesson_submission_code'),
              style: codeTextStyle(context, size: 0, color: cs.onSurface),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: AppButton(
              key: const Key('lesson_submission_reopen'),
              label: l10n.lessonCodeHistoryReopen,
              icon: Icons.code_rounded,
              variant: AppButtonVariant.secondary,
              onPressed: r.code == null
                  ? null
                  : () => Navigator.of(context).pop(r),
            ),
          ),
        ],
      ),
    );
  }

  static String _memory(int kb) => kb >= 1024
      ? '${(kb / 1024).toStringAsFixed(kb >= 10240 ? 0 : 1)} MB'
      : '$kb KB';
}

/// Dòng nhãn – giá trị phẳng, vạch ngăn dưới.
class _KvRow extends StatelessWidget {
  const _KvRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
            AppSpacing.hGap12,
            Expanded(
              flex: 3,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: tt.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
