import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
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

/// Tên học sinh của bài nộp, fallback tên mặc định (không hiện UUID).
String teacherSubmissionStudentName(
  AppLocalizations l10n,
  TeacherSubmission s, {
  String? fallback,
}) {
  if (s.studentName.isNotEmpty) return s.studentName;
  if ((fallback ?? '').trim().isNotEmpty) return fallback!;
  return l10n.teacherStudentFallbackName;
}

/// Dòng bài nộp: học sinh, giờ nộp · lần n / số lần, điểm hoặc trạng thái.
class TeacherSubmissionRow extends StatelessWidget {
  const TeacherSubmissionRow({
    super.key,
    required this.submission,
    required this.attempt,
    required this.onTap,
    this.attemptCount,
    this.bestScore,
  });
  final TeacherSubmission submission;
  final int attempt;
  final VoidCallback onTap;

  /// Khi gộp theo học sinh: tổng số lần nộp + điểm cao nhất.
  final int? attemptCount;
  final num? bestScore;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = submission;
    final at = s.createdAt;
    final name = teacherSubmissionStudentName(l10n, s);
    final count = attemptCount;
    return AppListRow(
      key: Key('teacher_submission_${s.id}'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      leading: TeacherClassAvatar(name),
      title: name,
      subtitle: [
        if (at != null) DateFormat('dd/MM HH:mm').format(at),
        if (count != null && count > 1)
          l10n.teacherSubmissionAttemptCount(count)
        else if (count == null && attempt > 1)
          l10n.teacherSubmissionAttempt(attempt),
        if (count != null &&
            count > 1 &&
            bestScore != null &&
            (s.pending || bestScore != s.score))
          l10n.teacherSubmissionBestScore('$bestScore'),
        if (s.language.isNotEmpty) teacherLanguageLabel(s.language),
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
    this.studentName,
  });
  final TeacherApi? api;
  final String submissionId;
  final String assignmentTitle;
  final int? attempt;

  /// Tên từ danh sách bài nộp: GET /submissions/:id có thể không kèm user
  final String? studentName;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final repo = teacherRepo<TeacherAssignmentRepository>(
      api,
      TeacherAssignmentRepositoryImpl.new,
    );
    return BlocProvider(
      create: (_) => TeacherLoadCubit<TeacherSubmission>(
        () => repo.submission(submissionId),
      )..load(),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.teacherAssignmentSubmissions)),
        body:
            BlocBuilder<
              TeacherLoadCubit<TeacherSubmission>,
              TeacherLoadState<TeacherSubmission>
            >(
              builder: (context, state) => TeacherLoadView<TeacherSubmission>(
                state: state,
                onRetry: context
                    .read<TeacherLoadCubit<TeacherSubmission>>()
                    .load,
                builder: _body,
              ),
            ),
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
          title: teacherSubmissionStudentName(l10n, s, fallback: studentName),
          status: Text(
            l10n.teacherSubmissionHeader(
              attempt ?? 1,
              at == null ? '–' : DateFormat('dd/MM HH:mm').format(at),
              teacherLanguageLabel(s.language),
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
        // Không có chi tiết từng test → chỉ giữ tóm tắt passed/total ở trên
        if (s.tests.isNotEmpty)
          TeacherSection(
            title: l10n.teacherTestcase,
            children: [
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
                        if (t['hidden'] == true)
                          l10n.teacherSubmissionHiddenTest,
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
            children: [_code(context, s.code, lineNumbers: true)],
          ),
      ],
    );
  }

  Widget _code(BuildContext context, String text, {bool lineNumbers = false}) {
    final cs = Theme.of(context).colorScheme;
    // 'monospace' không có trên iOS → fallback font mono của hệ thống
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontFamily: 'monospace',
      fontFamilyFallback: const [
        'Menlo',
        'Roboto Mono',
        'Courier New',
        'Courier',
      ],
      height: 1.4,
    );
    final lines = '\n'.allMatches(text).length + 1;
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: AppRadius.borderMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (lineNumbers) ...[
            Text(
              [for (var i = 1; i <= lines; i++) '$i'].join('\n'),
              textAlign: TextAlign.end,
              style: style?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SelectableText(text, style: style),
            ),
          ),
        ],
      ),
    );
  }
}
