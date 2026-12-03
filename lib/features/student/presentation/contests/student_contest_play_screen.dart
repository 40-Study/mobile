import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/contests/contest_play_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'open_contests.dart';
import 'widgets/contest_format.dart';
import 'widgets/contest_question_card.dart';
import 'widgets/contest_status_views.dart';

/// Làm bài cuộc thi QUIZ; cần [ContestPlayCubit] trong context.
class StudentContestPlayScreen extends StatefulWidget {
  const StudentContestPlayScreen({super.key, required this.contest});

  final ContestSummary contest;

  @override
  State<StudentContestPlayScreen> createState() =>
      _StudentContestPlayScreenState();
}

class _StudentContestPlayScreenState extends State<StudentContestPlayScreen>
    with WidgetsBindingObserver {
  static const _warning = Duration(minutes: 1);

  ContestSummary get contest => widget.contest;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Quay lại foreground: stopwatch có thể dừng khi máy ngủ → lấy lại deadline
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<ContestPlayCubit>().resync();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ContestPlayCubit, ContestPlayState>(
      buildWhen: (a, b) => a.status != b.status,
      builder: (context, state) {
        final inSession =
            state.status == ContestPlayStatus.playing ||
            state.status == ContestPlayStatus.submitting;
        return PopScope(
          canPop: !inSession,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final leave = await _confirmLeave(context);
            if (leave && context.mounted) Navigator.of(context).pop();
          },
          child: Scaffold(
            // Màn tập trung: ✕ thay ←, thanh tiến độ số câu đã trả lời
            appBar: AppBar(
              leading: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              title: Text(contest.title, overflow: TextOverflow.ellipsis),
              actions: [if (inSession) const _TimerBadge(warning: _warning)],
              bottom: inSession ? const _AnsweredProgress() : null,
            ),
            body: _body(context, state, l10n),
            bottomNavigationBar: inSession ? const _SubmitBar() : null,
          ),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    ContestPlayState state,
    AppLocalizations l10n,
  ) {
    final cubit = context.read<ContestPlayCubit>();
    switch (state.status) {
      case ContestPlayStatus.initial:
        return ContestMessageView(
          icon: Icons.timer_outlined,
          message: [
            l10n.studentContestReadyTitle,
            [
              if (contest.questionCount > 0)
                l10n.studentContestQuestionCount(contest.questionCount),
              if (contest.durationMinutes > 0)
                l10n.studentContestDuration(contest.durationMinutes),
            ].join(' · '),
            l10n.studentContestReadyBody,
          ].where((s) => s.isNotEmpty).join('\n\n'),
          action: FilledButton(
            key: const Key('contest_ready_start'),
            onPressed: () => cubit.start(contest.id),
            child: Text(l10n.studentContestStart),
          ),
        );
      case ContestPlayStatus.starting:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              AppSpacing.vGap12,
              Text(l10n.studentContestPreparing),
            ],
          ),
        );
      case ContestPlayStatus.startFailure:
        return ContestErrorView(
          title: l10n.studentContestStartFailed,
          failure: state.failure,
          onRetry: cubit.retryStart,
        );
      case ContestPlayStatus.playing:
      case ContestPlayStatus.submitting:
        return const _QuestionList();
      case ContestPlayStatus.submitted:
        return _Done(
          contest: contest,
          title: state.autoSubmitted
              ? l10n.studentContestAutoSubmittedTitle
              : l10n.studentContestSubmittedTitle,
          // Chỉ hiện điểm server trả, không tự chấm/tính "đạt"
          body: state.submitResult?.score == null
              ? null
              : l10n.studentContestServerScore(
                  ContestFormat.score(l10n, state.submitResult!.score),
                  ContestFormat.score(l10n, state.submitResult!.totalPoints),
                ),
          showResult: true,
        );
      case ContestPlayStatus.alreadySubmitted:
        return _Done(
          contest: contest,
          title: l10n.studentContestErrorAlreadySubmitted,
          body: l10n.studentContestAlreadySubmittedBody,
          showResult: true,
        );
      case ContestPlayStatus.expired:
        return _Done(
          contest: contest,
          title: l10n.studentContestExpiredTitle,
          body: l10n.studentContestExpiredInfo,
          showResult: false,
        );
    }
  }

  static Future<bool> _confirmLeave(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.studentContestLeaveTitle),
        content: Text(l10n.studentContestLeaveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.studentContestKeepWorking),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.studentContestLeave),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

class _TimerBadge extends StatelessWidget {
  const _TimerBadge({required this.warning});

  final Duration warning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return BlocSelector<ContestPlayCubit, ContestPlayState, Duration?>(
      selector: (s) => s.remaining,
      builder: (context, remaining) {
        final low = remaining != null && remaining <= warning;
        return Semantics(
          label: l10n.studentContestTimeLeft,
          child: Container(
            key: const Key('contest_timer'),
            margin: const EdgeInsets.only(right: AppSpacing.md),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: low ? cs.errorContainer : cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              remaining == null ? '—' : ContestFormat.clock(remaining),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
                color: low ? cs.onErrorContainer : cs.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuestionList extends StatelessWidget {
  const _QuestionList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ContestPlayCubit, ContestPlayState>(
      buildWhen: (a, b) =>
          a.answers != b.answers ||
          a.status != b.status ||
          a.isTimeUp != b.isTimeUp ||
          a.failure != b.failure,
      builder: (context, state) {
        final questions = state.session?.questions ?? const [];
        if (questions.isEmpty) {
          return ContestMessageView(
            icon: Icons.quiz_outlined,
            message: l10n.studentContestNoQuestions,
          );
        }
        final cubit = context.read<ContestPlayCubit>();
        final failure = state.failure;
        return ListView(
          padding: AppSpacing.paddingLg,
          children: [
            if (state.isTimeUp)
              _Banner(
                text: state.status == ContestPlayStatus.submitting
                    ? l10n.studentContestTimeUp
                    : l10n.studentContestTimeUpRetry,
              ),
            if (failure != null && state.status == ContestPlayStatus.playing)
              _Banner(
                key: const Key('contest_submit_error'),
                text: l10n.studentContestSubmitFailed(
                  ContestFormat.failure(l10n, failure),
                ),
                error: true,
              ),
            for (var i = 0; i < questions.length; i++) ...[
              ContestQuestionCard(
                index: i,
                question: questions[i],
                draft: state.answers[questions[i].id],
                enabled: state.canEdit,
                onToggle: (id) => cubit.toggleOption(questions[i], id),
                onText: (text) => cubit.setText(questions[i], text),
              ),
              AppSpacing.vGap12,
            ],
          ],
        );
      },
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({super.key, required this.text, this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: error ? cs.errorContainer : context.tokens.streakContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        text,
        style: TextStyle(color: error ? cs.onErrorContainer : cs.onSurface),
      ),
    );
  }
}

class _SubmitBar extends StatelessWidget {
  const _SubmitBar();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ContestPlayCubit, ContestPlayState>(
      buildWhen: (a, b) =>
          a.status != b.status ||
          a.answers != b.answers ||
          a.failure != b.failure,
      builder: (context, state) {
        final total = state.session?.questions.length ?? 0;
        final submitting = state.status == ContestPlayStatus.submitting;
        final cs = Theme.of(context).colorScheme;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.studentContestAnswered(state.answeredCount, total),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  AppSpacing.hGap12,
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(120, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.borderMd,
                      ),
                    ),
                    key: const Key('contest_submit'),
                    onPressed: submitting
                        ? null
                        : () => _confirmSubmit(context, state, total),
                    child: Text(
                      submitting
                          ? l10n.studentContestSubmitting
                          : state.failure != null
                          ? l10n.studentContestRetrySubmit
                          : l10n.studentContestSubmit,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmSubmit(
    BuildContext context,
    ContestPlayState state,
    int total,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ContestPlayCubit>();
    // Hết giờ thì nộp lại ngay, không hỏi
    if (state.isTimeUp) {
      await cubit.submit();
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.studentContestSubmitConfirmTitle),
        content: Text(
          l10n.studentContestSubmitConfirmBody(state.answeredCount, total),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.studentContestKeepWorking),
          ),
          FilledButton(
            key: const Key('contest_submit_confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.studentContestSubmit),
          ),
        ],
      ),
    );
    if (ok == true) await cubit.submit();
  }
}

class _Done extends StatelessWidget {
  const _Done({
    required this.contest,
    required this.title,
    required this.body,
    required this.showResult,
  });

  final ContestSummary contest;
  final String title;
  final String? body;
  final bool showResult;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ContestMessageView(
      icon: showResult ? Icons.task_alt_rounded : Icons.timer_off_outlined,
      message: [title, ?body].join('\n\n'),
      action: showResult
          ? FilledButton(
              key: const Key('contest_play_view_result'),
              onPressed: () =>
                  openContestResult(context, contest, replace: true),
              child: Text(l10n.studentContestViewResult),
            )
          : OutlinedButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(l10n.studentContestBackToContest),
            ),
    );
  }
}

/// Thanh tiến độ dưới AppBar: số câu đã trả lời / tổng.
class _AnsweredProgress extends StatelessWidget implements PreferredSizeWidget {
  const _AnsweredProgress();

  @override
  Size get preferredSize => const Size.fromHeight(AppSpacing.sm + 2);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return BlocBuilder<ContestPlayCubit, ContestPlayState>(
      buildWhen: (a, b) => a.answers != b.answers || a.session != b.session,
      builder: (context, state) {
        final total = state.session?.questions.length ?? 0;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.xs,
          ),
          child: AppProgressBar(
            value: total == 0 ? 0 : state.answeredCount / total,
            height: 6,
            color: cs.primary,
          ),
        );
      },
    );
  }
}
