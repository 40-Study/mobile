import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Nhãn + tone cho trạng thái một testcase (BE trả ACCEPTED, WRONG_ANSWER…).
(String, TeacherTone) teacherTestStatus(AppLocalizations l10n, String raw) {
  final s = raw.toLowerCase();
  if (s == 'accepted' || s == 'passed') {
    return (l10n.teacherSubmissionTestPassed, TeacherTone.success);
  }
  if (s.contains('wrong')) {
    return (l10n.teacherSubmissionTestFailed, TeacherTone.danger);
  }
  if (s.contains('time')) {
    return (l10n.teacherSubmissionTestTimeout, TeacherTone.danger);
  }
  if (s.contains('error')) {
    return (l10n.teacherSubmissionTestError, TeacherTone.danger);
  }
  if (s == 'pending' || s == 'running' || s == 'processing' || s.isEmpty) {
    return (l10n.teacherSubmissionTestRunning, TeacherTone.primary);
  }
  return (l10n.teacherSubmissionTestSkipped, TeacherTone.neutral);
}

/// Dòng bài nộp: học sinh, giờ nộp · lần n, điểm hoặc trạng thái chữ.
class TeacherSubmissionRow extends StatelessWidget {
  const TeacherSubmissionRow({
    super.key,
    required this.submission,
    required this.attempt,
    required this.onTap,
  });
  final TeacherSubmission submission;
  final int attempt;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = submission;
    final at = s.createdAt;
    return AppListRow(
      key: Key('teacher_submission_${s.id}'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      leading: TeacherClassAvatar(s.studentName),
      title: s.studentName,
      subtitle: [
        if (at != null) DateFormat('dd/MM HH:mm').format(at),
        if (attempt > 1) l10n.teacherSubmissionAttempt(attempt),
        if (s.late) l10n.teacherSubmissionLateBy,
      ].join(' · '),
      trailing: s.pending
          ? TeacherStatus(
              l10n.teacherSubmissionGrading,
              tone: TeacherTone.primary,
            )
          : TeacherToneText('${s.score}', tone: teacherScoreTone(s.score / 10)),
      onTap: onTap,
    );
  }
}

/// Chi tiết bài nộp (chỉ xem): BE không có trường nhận xét nên không có nút lưu.
class TeacherSubmissionDetail extends StatelessWidget {
  const TeacherSubmissionDetail({
    super.key,
    this.api,
    required this.submissionId,
    this.assignmentTitle = '',
    this.attempt,
  });
  final TeacherApi? api;
  final String submissionId;
  final String assignmentTitle;
  final int? attempt;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final service = api ?? TeacherApi();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherAssignmentSubmissions)),
      body: TeacherAsyncView<TeacherSubmission>(
        load: () async => TeacherSubmission(
          toolPayload(await service.get('/submissions/$submissionId')),
        ),
        builder: (context, s) => _body(context, s),
      ),
    );
  }

  Widget _body(BuildContext context, TeacherSubmission s) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final at = s.createdAt;
    final done = s.tests.where((t) {
      final st = '${t['status'] ?? ''}'.toLowerCase();
      return st.isNotEmpty && st != 'pending' && st != 'running';
    }).length;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        TeacherDetailHeader(
          overline: assignmentTitle,
          title: s.studentName,
          status: Text(
            l10n.teacherSubmissionHeader(
              attempt ?? 1,
              at == null ? '–' : DateFormat('dd/MM HH:mm').format(at),
              s.language,
            ),
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: s.pending
              ? Wrap(
                  spacing: AppSpacing.lg,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TeacherStatus(
                      s.tests.isEmpty
                          ? l10n.teacherSubmissionUngraded
                          : l10n.teacherSubmissionRunning,
                      tone: s.tests.isEmpty
                          ? TeacherTone.neutral
                          : TeacherTone.primary,
                    ),
                    if (s.tests.isNotEmpty)
                      TeacherInlineStats(
                        items: [('$done/${s.tests.length}', '')],
                      ),
                  ],
                )
              : Wrap(
                  spacing: AppSpacing.lg,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${s.score}',
                            style: tt.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: teacherToneColor(
                                context,
                                teacherScoreTone(s.score / 10) ==
                                        TeacherTone.neutral
                                    ? TeacherTone.primary
                                    : teacherScoreTone(s.score / 10),
                              ),
                            ),
                          ),
                          TextSpan(
                            text: ' ${l10n.teacherSubmissionScoreUnit}',
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TeacherInlineStats(
                      items: [('${s.passed}/${s.total}', l10n.teacherTestcase)],
                    ),
                    if (s.late)
                      TeacherStatus(
                        l10n.teacherSubmissionLate,
                        tone: TeacherTone.warning,
                      ),
                  ],
                ),
        ),
        if (s.compileOutput != null)
          TeacherSection(
            title: l10n.teacherSubmissionCompile,
            children: [_code(context, s.compileOutput!)],
          ),
        TeacherSection(
          title: l10n.teacherTestcase,
          children: [
            if (s.tests.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(
                  l10n.teacherSubmissionNoTests,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            for (final t in s.tests)
              Builder(
                builder: (context) {
                  final (label, tone) = teacherTestStatus(
                    l10n,
                    '${t['status'] ?? ''}',
                  );
                  final ms = (t['execution_time_ms'] as num?)?.toInt();
                  return AppListRow(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    title: [
                      l10n.teacherTestcaseTitle(
                        (t['number'] as num?)?.toInt() ?? 0,
                      ),
                      if (t['hidden'] == true) l10n.teacherSubmissionHiddenTest,
                    ].join(' '),
                    subtitle: [
                      if (ms != null) '${ms}ms',
                      if ('${t['error'] ?? ''}'.isNotEmpty) '${t['error']}',
                    ].join(' · '),
                    trailing: TeacherStatus(label, tone: tone),
                  );
                },
              ),
          ],
        ),
        if (s.code.isNotEmpty)
          TeacherSection(
            title: l10n.teacherSubmissionCode,
            children: [_code(context, s.code)],
          ),
      ],
    );
  }

  Widget _code(BuildContext context, String text) => Container(
    margin: const EdgeInsets.only(top: AppSpacing.xs),
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: AppRadius.borderMd,
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SelectableText(
        text,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
      ),
    ),
  );
}
