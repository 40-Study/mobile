import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/teacher_assignment_manage_api.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// "05/12, 23:59" theo giờ máy.
String teacherManageTime(DateTime value) =>
    DateFormat('dd/MM, HH:mm').format(value.toLocal());

/// Verdict BE (`wrong_answer`) → "Wrong Answer".
String teacherVerdictLabel(String verdict) => verdict
    .split(RegExp(r'[_\s]+'))
    .where((w) => w.isNotEmpty)
    .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
    .join(' ');

/// Điểm bài nộp 0..100 → thang 10.
String teacherManageScore10(num score) => teacherScore(score / 10);

Widget _textAction(String label, VoidCallback? onPressed, {Key? key}) =>
    TextButton(key: key, onPressed: onPressed, child: Text(label));

class _ScoreTrail extends StatelessWidget {
  const _ScoreTrail(this.score, this.caption);
  final String score, caption;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      TeacherToneText(score, tone: TeacherTone.neutral),
      Text(
        caption,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}

/// Một học viên trong tab Học viên: dòng phụ + đuôi theo `state`.
class TeacherRosterTile extends StatelessWidget {
  const TeacherRosterTile({
    super.key,
    required this.row,
    required this.canWrite,
    required this.now,
    this.onOpen,
    this.onRemind,
    this.onUndoZero,
    this.onExtension,
  });
  final RosterRow row;
  final bool canWrite;
  final DateTime now;
  final VoidCallback? onOpen, onRemind, onUndoZero, onExtension;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sub = row.submission;
    final ext = row.extension;
    final lines = <String>[];
    Widget? trailing;
    if (row.notSubmitted) {
      final parts = [l10n.teacherAssignmentNotSubmittedLabel];
      if (row.lastRemindedAt != null) {
        parts.add(
          l10n.teacherManageRemindedOn(
            teacherClassShortDate(row.lastRemindedAt),
          ),
        );
      }
      if (row.grade?.autoZero == true) parts.add(l10n.teacherManageAutoZero);
      lines.add(parts.join(' · '));
      final wait = row.canRemindAt;
      if (wait != null && wait.isAfter(now)) {
        lines.add(
          l10n.teacherManageRemindAgainAt(
            DateFormat('HH:mm').format(wait.toLocal()),
          ),
        );
      }
      if (row.grade?.autoZero == true && row.grade?.isFinal != true) {
        if (canWrite) {
          trailing = _textAction(l10n.teacherManageUndoZero, onUndoZero);
        }
      } else if (ext != null && ext.pending) {
        trailing = _textAction(l10n.teacherManageView, onExtension);
      } else if (canWrite && row.remindable(now)) {
        trailing = _textAction(
          l10n.teacherManageRemind,
          onRemind,
          key: Key('remind_${row.studentId}'),
        );
      }
    } else if (sub != null) {
      if (sub.regrading) {
        lines.add(l10n.teacherManageRegrading);
      } else {
        final parts = <String>[
          if (sub.verdict.isNotEmpty) teacherVerdictLabel(sub.verdict),
          if (sub.total > 0) l10n.teacherManageTests(sub.passed, sub.total),
          if (row.attempts > 1)
            l10n.teacherManageAttempts(row.attempts)
          else if (sub.submittedAt != null)
            l10n.teacherManageSubmittedOn(
              teacherClassShortDate(sub.submittedAt),
            ),
          if (sub.isLate) l10n.teacherManageLate,
        ];
        lines.add(parts.join(' · '));
      }
      trailing = switch (row.state) {
        _ when sub.regrading => TeacherStatus(
          l10n.teacherManageStateJudging,
          tone: TeacherTone.primary,
        ),
        RosterState.finalized => _ScoreTrail(
          teacherScore(row.grade?.score ?? 0),
          l10n.teacherManageStateFinalized,
        ),
        RosterState.awaiting => _ScoreTrail(
          teacherManageScore10(sub.score),
          l10n.teacherManageAwaiting,
        ),
        RosterState.needsManualGrading => TeacherStatus(
          l10n.teacherManageStateManual,
          tone: TeacherTone.warning,
        ),
        RosterState.judging => TeacherStatus(
          l10n.teacherManageStateJudging,
          tone: TeacherTone.primary,
        ),
        RosterState.stuckPending => TeacherStatus(
          l10n.teacherManageStateStuck,
          tone: TeacherTone.danger,
        ),
        RosterState.judgeError => TeacherStatus(
          l10n.teacherManageStateJudgeError,
          tone: TeacherTone.danger,
        ),
        _ => null,
      };
    }
    if (ext != null) {
      final active = ext.activeUntil;
      if (ext.pending && ext.requestedUntil != null) {
        lines.add(
          l10n.teacherManageExtensionPending(
            teacherManageTime(ext.requestedUntil!),
          ),
        );
      } else if (active != null && active.isAfter(now)) {
        lines.add(l10n.teacherManageExtensionActive(teacherManageTime(active)));
      }
    }
    return AppListRow(
      leading: TeacherClassAvatar(row.name),
      title: row.name.isEmpty ? l10n.teacherStudentFallbackName : row.name,
      subtitle: lines.join('\n'),
      trailing: trailing,
      onTap: sub == null ? null : onOpen,
      showChevron: false,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
    );
  }
}

/// Tab Thống kê: chỉ số, cảnh báo đề, phân bố điểm, test sai, chưa nộp.
class TeacherAssignmentStatsView extends StatelessWidget {
  const TeacherAssignmentStatsView({
    super.key,
    required this.stats,
    required this.canWrite,
    required this.now,
    this.onRemind,
  });
  final AssignmentStats stats;
  final bool canWrite;
  final DateTime now;
  final ValueChanged<String>? onRemind;

  String _rate(double value) => NumberFormat('#0.#', 'vi').format(value);

  String? _warning(AppLocalizations l10n, Map<String, dynamic> w) {
    final value = _rate(num.tryParse('${w['value']}')?.toDouble() ?? 0);
    return switch (w['code']) {
      'LOW_ACCEPTED_RATE' => l10n.teacherManageQualityLowAccepted(value),
      'TEST_HOTSPOT' => l10n.teacherManageQualityHotspot(
        int.tryParse('${w['test_number']}') ?? 0,
        value,
      ),
      'MANY_COMPILE_ERRORS' => l10n.teacherManageQualityCompile(value),
      _ => w['message']?.toString(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final warnings = stats.qualityWarnings
        .map((w) => _warning(l10n, w))
        .whereType<String>()
        .toList();
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        TeacherSection(
          children: [
            TeacherInlineStats(
              items: [
                (
                  '${_rate(stats.acceptedRate)}%',
                  l10n.teacherManageAcceptedRate,
                ),
                ('${stats.lateCount}', l10n.teacherManageLateCount),
                ('${stats.finalizedCount}', l10n.teacherManageStateFinalized),
              ],
            ),
          ],
        ),
        if (warnings.isNotEmpty)
          TeacherNote(
            title: l10n.teacherManageQualityTitle,
            text: warnings.join('\n'),
            tone: TeacherTone.warning,
            icon: Icons.warning_amber_rounded,
          ),
        TeacherSection(
          title: l10n.teacherManageScoreDistribution,
          children: [
            if (stats.gradedCount == 0 || stats.scoreDistribution.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Text(l10n.teacherManageNoGraded),
              )
            else
              _ScoreBars(buckets: stats.scoreDistribution),
          ],
        ),
        if (stats.mostFailedTests.isNotEmpty)
          TeacherSection(
            title: l10n.teacherManageFailedTests,
            children: [
              for (final t in stats.mostFailedTests)
                AppListRow(
                  title: [
                    l10n.teacherManageTestNumber(t.number),
                    if (t.hidden) l10n.teacherManageTestHidden,
                  ].join(' · '),
                  subtitle: l10n.teacherManageTestFailed(
                    t.failedCount,
                    t.runCount,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                ),
            ],
          ),
        if (stats.notSubmitted.isNotEmpty)
          TeacherSection(
            title: l10n.teacherManageNotSubmittedSection(
              stats.notSubmitted.length,
            ),
            children: [
              for (final s in stats.notSubmitted)
                AppListRow(
                  leading: TeacherClassAvatar(s.name),
                  title: s.name,
                  subtitle: [
                    if (s.lastRemindedAt != null)
                      l10n.teacherManageRemindedOn(
                        teacherClassShortDate(s.lastRemindedAt),
                      ),
                    if (s.canRemindAt != null && s.canRemindAt!.isAfter(now))
                      l10n.teacherManageRemindAgainAt(
                        DateFormat('HH:mm').format(s.canRemindAt!.toLocal()),
                      ),
                  ].join(' · '),
                  trailing:
                      canWrite &&
                          onRemind != null &&
                          (s.canRemindAt == null ||
                              !s.canRemindAt!.isAfter(now))
                      ? _textAction(
                          l10n.teacherManageRemind,
                          () => onRemind!(s.studentId),
                        )
                      : null,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                ),
            ],
          ),
      ],
    );
  }
}

/// Cột phân bố điểm (thang 10 theo khoảng 0..100 của BE).
class _ScoreBars extends StatelessWidget {
  const _ScoreBars({required this.buckets});
  final List<ScoreBucket> buckets;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final peak = buckets.fold<int>(1, (m, b) => b.count > m ? b.count : m);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: SizedBox(
        height: 110,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final b in buckets)
              Expanded(
                child: Semantics(
                  label: '${b.from}–${b.to}: ${b.count}',
                  excludeSemantics: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (b.count > 0)
                          Text('${b.count}', style: tt.labelSmall),
                        Container(
                          height: 70 * b.count / peak,
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${b.from ~/ 10}',
                          style: tt.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Tab Gia hạn: chờ duyệt (bấm để xử lý) và đã xử lý.
class TeacherExtensionRequestsView extends StatelessWidget {
  const TeacherExtensionRequestsView({
    super.key,
    required this.requests,
    required this.canWrite,
    required this.onDecide,
  });
  final List<ExtensionRequest> requests;
  final bool canWrite;
  final ValueChanged<ExtensionRequest> onDecide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pending = requests.where((r) => r.pending).toList();
    final done = requests.where((r) => !r.pending).toList();
    if (requests.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [Text(l10n.teacherManageExtEmpty)],
      );
    }
    String until(DateTime? d) => d == null ? '' : teacherManageTime(d);
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        if (pending.isNotEmpty)
          TeacherSection(
            title: l10n.teacherManageExtPending(pending.length),
            children: [
              for (final r in pending)
                AppListRow(
                  leading: TeacherClassAvatar(r.studentName),
                  title: l10n.teacherManageExtRow(
                    r.studentName,
                    until(r.requestedUntil),
                  ),
                  subtitle: [
                    if (r.reason.isNotEmpty) '"${r.reason}"',
                    if (r.createdAt != null)
                      l10n.teacherManageExtSent(
                        teacherClassShortDate(r.createdAt),
                      ),
                  ].join(' · '),
                  trailing: canWrite
                      ? _textAction(
                          l10n.teacherManageExtHandle,
                          () => onDecide(r),
                          key: Key('ext_${r.id}'),
                        )
                      : null,
                  onTap: canWrite ? () => onDecide(r) : null,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                ),
            ],
          ),
        if (done.isNotEmpty)
          TeacherSection(
            title: l10n.teacherManageExtDone,
            children: [
              for (final r in done)
                AppListRow(
                  leading: TeacherClassAvatar(r.studentName),
                  title: l10n.teacherManageExtRow(
                    r.studentName,
                    until(r.approvedUntil ?? r.requestedUntil),
                  ),
                  subtitle: [
                    if (r.reviewedAt != null)
                      teacherClassShortDate(r.reviewedAt),
                    if ((r.reviewNote ?? '').isNotEmpty) '"${r.reviewNote}"',
                  ].join(' · '),
                  trailing: r.status == 'approved'
                      ? TeacherStatus(
                          l10n.teacherManageExtApproved,
                          tone: TeacherTone.success,
                        )
                      : TeacherStatus(
                          l10n.teacherManageExtRejected,
                          tone: TeacherTone.danger,
                        ),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                ),
            ],
          ),
      ],
    );
  }
}

/// Lỗi tải một phần (roster/thống kê/gia hạn) trong tab, có nút thử lại.
Widget teacherManageTabError(Failure failure, VoidCallback onRetry) => ListView(
  children: [TeacherErrorView(failure: failure, onRetry: onRetry)],
);
