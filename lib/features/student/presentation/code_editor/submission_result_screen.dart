import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/data/submissions/code_languages.dart';
import 'package:study/features/student/data/submissions/code_submission_locator.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';
import 'package:study/features/student/presentation/code_editor/cubit/submission_result_cubit.dart';
import 'package:study/features/student/presentation/code_editor/open_code_editor.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_text.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Kết quả một lần nộp. Bài tập lớp chấm nền → tự hỏi lại tới khi có verdict.
/// Pop trả về lần nộp được chọn "Mở trong editor" từ lịch sử (nếu có).
class SubmissionResultScreen extends StatefulWidget {
  const SubmissionResultScreen({
    super.key,
    required this.result,
    this.repository,
    this.assignmentId,
    this.showEdit = true,
  });

  final CodeJudgeResult result;
  final CodeSubmissionRepository? repository;

  /// Có → hiện nút "Lịch sử nộp" và poll khi đang chấm.
  final String? assignmentId;
  final bool showEdit;

  @override
  State<SubmissionResultScreen> createState() => _SubmissionResultScreenState();
}

class _SubmissionResultScreenState extends State<SubmissionResultScreen> {
  late final CodeSubmissionRepository _repo =
      widget.repository ?? codeSubmissionRepository();
  late final SubmissionResultCubit _cubit = SubmissionResultCubit(
    _repo,
    widget.result,
  );

  @override
  void initState() {
    super.initState();
    if (widget.assignmentId != null) _cubit.start();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _history() async {
    final picked = await openSubmissionHistory(
      context,
      assignmentId: widget.assignmentId!,
      repository: _repo,
    );
    if (picked != null && mounted) Navigator.of(context).pop(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<SubmissionResultCubit, SubmissionResultState>(
      bloc: _cubit,
      builder: (context, state) {
        final r = state.result;
        final pending = r.verdict == CodeVerdict.pending;
        final buttons = <Widget>[
          if (widget.assignmentId != null)
            AppButton(
              key: const Key('result_history'),
              label: l10n.studentCodeHistoryTitle,
              variant: AppButtonVariant.secondary,
              onPressed: _history,
            ),
          if (widget.showEdit)
            AppButton(
              key: const Key('result_edit'),
              label: l10n.studentCodeEditCode,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
        ];
        return Scaffold(
          backgroundColor: context.surfaceBg,
          appBar: AppBar(title: Text(l10n.studentCodeResultTitle)),
          body: pending
              ? _Judging(
                  timedOut: state.timedOut,
                  polling: state.polling,
                  failed: state.failure != null,
                  onRetry: _cubit.start,
                )
              : _ResultBody(result: r),
          bottomNavigationBar: buttons.isEmpty
              ? null
              : SafeArea(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border(
                        top: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          for (final (i, b) in buttons.indexed) ...[
                            if (i > 0) AppSpacing.hGap8,
                            Expanded(child: b),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _Judging extends StatelessWidget {
  const _Judging({
    required this.timedOut,
    required this.polling,
    required this.failed,
    required this.onRetry,
  });

  final bool timedOut;
  final bool polling;
  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (timedOut || failed) {
      return AppStateView(
        icon: Icons.hourglass_bottom_rounded,
        title: l10n.studentCodeVerdictPending,
        message: failed
            ? l10n.studentCodeErrUnknown
            : l10n.studentCodeJudgingSlow,
        actionLabel: l10n.tryAgainButton,
        onAction: onRetry,
      );
    }
    final tt = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              AppSpacing.vGap16,
              Text(
                l10n.studentCodeJudging,
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              AppSpacing.vGap4,
              Text(
                l10n.studentCodeJudgingHint,
                textAlign: TextAlign.center,
                style: tt.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody({required this.result});

  final CodeJudgeResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final r = result;
    final color = codeVerdictColor(context, r.verdict);
    final compile = r.verdict == CodeVerdict.compilationError;
    final unavailable = r.verdict == CodeVerdict.judgeUnavailable;
    final created = r.createdAt;
    final lang = codeLanguageLabel(r.language);
    final sub = created == null
        ? lang
        : l10n.studentCodeResultSubtitle(lang, formatCodeDateTime(created));

    return ListView(
      key: const Key('submission_result'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.codeVerdict(r.verdict),
            key: const Key('result_verdict'),
            textAlign: TextAlign.center,
            style: tt.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ),
        AppSpacing.vGap4,
        Text(
          sub,
          textAlign: TextAlign.center,
          style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        ),
        if (compile || unavailable) ...[
          AppSpacing.vGap16,
          Text(
            unavailable
                ? l10n.studentCodeJudgeUnavailableNote
                : l10n.studentCodeCompileNote,
            textAlign: TextAlign.center,
            style: tt.bodyMedium,
          ),
        ] else ...[
          AppSpacing.vGap24,
          Wrap(
            alignment: WrapAlignment.spaceEvenly,
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.md,
            children: [
              CodeInlineStat(
                value: '${r.score}',
                unit: r.maxScore != 100 ? '/${r.maxScore}' : null,
                label: l10n.studentCodeStatScore,
              ),
              CodeInlineStat(
                value: '${r.passed}/${r.total}',
                label: l10n.studentCodeStatPassed,
              ),
              CodeInlineStat(
                value: l10n.studentCodeMs(r.slowestMs),
                label: l10n.studentCodeStatSlowest,
              ),
            ],
          ),
          if (r.isLate && r.latePenaltyPercent > 0) ...[
            AppSpacing.vGap12,
            Center(
              child: _Chip(
                key: const Key('result_late'),
                label: l10n.studentCodeLatePenalty(r.latePenaltyPercent),
                color: context.tokens.warningText,
              ),
            ),
          ],
          if (r.isPassed != null) ...[
            AppSpacing.vGap12,
            Center(
              child: _Chip(
                label: r.isPassed!
                    ? l10n.studentCodeLessonPassed
                    : l10n.studentCodeLessonNotPassed,
                color: r.isPassed!
                    ? context.tokens.success
                    : cs.onSurfaceVariant,
              ),
            ),
          ],
        ],
        AppSpacing.vGap24,
        if (compile) ...[
          AppSectionTitle(l10n.studentCodeCompileOutput),
          CodeMonoBlock(r.compileOutput ?? '', error: true),
        ] else if (r.tests.isNotEmpty) ...[
          AppSectionTitle(l10n.studentCodeTestcases),
          for (final (i, t) in r.tests.indexed) ...[
            if (i > 0) const Divider(height: 1),
            _TestRow(test: t),
          ],
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({super.key, required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: AppRadius.borderFull,
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: color,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

/// Một test: bấm mở Input / Mong đợi / Thực tế (test công khai).
class _TestRow extends StatefulWidget {
  const _TestRow({required this.test});
  final CodeTestResult test;

  @override
  State<_TestRow> createState() => _TestRowState();
}

class _TestRowState extends State<_TestRow> {
  late bool _open =
      !widget.test.hidden &&
      widget.test.verdict != CodeVerdict.accepted &&
      widget.test.input != null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final t = widget.test;
    final ok = t.verdict == CodeVerdict.accepted;
    final color = codeVerdictColor(context, t.verdict);
    final canOpen = !t.hidden && (t.input != null || t.error != null);
    final subtitle = ok || t.timeMs > 0
        ? l10n.studentCodeMs(t.timeMs)
        : l10n.codeTestStatus(t.verdict);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: canOpen ? () => setState(() => _open = !_open) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 1.5),
                    ),
                    child: Text(
                      '${t.number}',
                      style: tt.labelMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.hidden
                              ? l10n.studentCodeTestHidden
                              : l10n.studentCodeTestTitle(t.number),
                          style: tt.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    l10n.codeTestStatus(t.verdict),
                    style: tt.labelLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (canOpen)
                    Icon(
                      _open
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: cs.onSurfaceVariant,
                    ),
                ],
              ),
            ),
          ),
        ),
        if (_open && canOpen)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 42,
              bottom: AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (t.input != null) ...[
                  CodeLabel(l10n.studentCodeInput),
                  CodeMonoBlock(t.input!),
                ],
                if (t.expected != null) ...[
                  CodeLabel(l10n.studentCodeExpected),
                  CodeMonoBlock(t.expected!),
                ],
                CodeLabel(l10n.studentCodeActual),
                CodeMonoBlock(
                  t.output ?? l10n.studentCodeOutputEmpty,
                  error: !ok,
                ),
                if (t.error != null) CodeMonoBlock(t.error!, error: true),
              ],
            ),
          ),
      ],
    );
  }
}
