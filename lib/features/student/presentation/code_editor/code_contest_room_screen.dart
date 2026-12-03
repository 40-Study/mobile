import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/submissions/code_submission_locator.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';
import 'package:study/features/student/presentation/code_editor/cubit/code_contest_room_cubit.dart';
import 'package:study/features/student/presentation/code_editor/open_code_editor.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_countdown.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_text.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_widgets.dart';
import 'package:study/features/student/presentation/contests/open_contests.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Phòng thi lập trình: luật + Bắt đầu, đồng hồ, danh sách đề, Kết thúc.
class CodeContestRoomScreen extends StatefulWidget {
  const CodeContestRoomScreen({
    super.key,
    required this.contest,
    this.repository,
  });

  final ContestSummary contest;
  final CodeSubmissionRepository? repository;

  @override
  State<CodeContestRoomScreen> createState() => _CodeContestRoomScreenState();
}

class _CodeContestRoomScreenState extends State<CodeContestRoomScreen> {
  late final CodeSubmissionRepository _repo =
      widget.repository ?? codeSubmissionRepository();
  late final CodeContestRoomCubit _cubit = CodeContestRoomCubit(
    _repo,
    widget.contest.id,
  )..load();
  bool _expired = false;

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  static String _letter(int i) => String.fromCharCode(65 + i % 26);

  DateTime? _localDeadline(CodeContestRoomState s) =>
      s.session?.deadlineAt?.subtract(s.clockOffset);

  Future<void> _openProblem(
    CodeContestRoomState s,
    int index,
    ContestCodeProblem p,
  ) async {
    await openContestCodeProblem(
      context,
      contestId: widget.contest.id,
      problem: p,
      letter: _letter(index),
      deadline: _localDeadline(s),
      repository: _repo,
    );
    if (mounted) await _cubit.load();
  }

  Future<void> _finish(CodeContestRoomState s) async {
    final l10n = AppLocalizations.of(context)!;
    final session = s.session!;
    final deadline = _localDeadline(s);
    final left = formatCountdown(
      deadline == null ? Duration.zero : deadline.difference(DateTime.now()),
    );
    final unsubmitted = session.problems
        .where((p) => session.bestScore(p.id) == null)
        .length;
    final ok = await showCodeConfirmSheet(
      context,
      icon: Icons.flag_outlined,
      title: l10n.studentCodeRoomFinishTitle,
      message: unsubmitted > 0
          ? l10n.studentCodeRoomFinishMessage(left, unsubmitted)
          : l10n.studentCodeRoomFinishMessageAll(left),
      cancelLabel: l10n.studentCodeRoomContinue,
      confirmLabel: l10n.studentCodeRoomFinishConfirm,
      danger: true,
    );
    if (ok && mounted) await _cubit.finish();
  }

  // my-result của backend dựa trên attempt quiz → coding xem điểm ngay tại
  // phòng thi + bảng xếp hạng
  void _viewLeaderboard() => openContestLeaderboard(context, widget.contest);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<CodeContestRoomCubit, CodeContestRoomState>(
      bloc: _cubit,
      listenWhen: (a, b) =>
          (b.actionFailure != null && a.actionFailure != b.actionFailure) ||
          (a.session?.finished != true && b.session?.finished == true),
      listener: (context, state) {
        final f = state.actionFailure;
        if (f != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.codeError(f))));
        }
      },
      builder: (context, state) {
        final session = state.session;
        Widget body;
        Widget? footer;
        if (session == null) {
          body = state.status == CodeContestRoomStatus.failure
              ? AppStateView(
                  icon: Icons.cloud_off_rounded,
                  title: l10n.codeError(state.failure!),
                  actionLabel: l10n.tryAgainButton,
                  onAction: _cubit.load,
                  isError: true,
                )
              : const Center(child: CircularProgressIndicator());
        } else if (!session.started) {
          body = _Intro(contest: widget.contest, session: session);
          footer = AppButton(
            key: const Key('room_start'),
            label: l10n.studentCodeRoomStart,
            icon: Icons.play_arrow_rounded,
            loading: state.starting,
            onPressed: state.starting ? null : _cubit.start,
          );
        } else {
          final ended = session.finished || !session.canSubmit || _expired;
          body = _Room(
            session: session,
            deadline: _localDeadline(state),
            ended: ended,
            letter: _letter,
            onExpired: () {
              setState(() => _expired = true);
              _cubit.load();
            },
            onOpen: ended ? null : (i, p) => _openProblem(state, i, p),
          );
          footer = ended
              ? AppButton(
                  key: const Key('room_leaderboard'),
                  label: l10n.studentContestViewLeaderboard,
                  icon: Icons.leaderboard_outlined,
                  onPressed: _viewLeaderboard,
                )
              : AppButton(
                  key: const Key('room_finish'),
                  label: l10n.studentCodeRoomFinish,
                  variant: AppButtonVariant.secondary,
                  loading: state.finishing,
                  onPressed: state.finishing ? null : () => _finish(state),
                );
        }
        return Scaffold(
          backgroundColor: context.surfaceBg,
          appBar: AppBar(
            title: Text(
              widget.contest.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: RefreshIndicator(onRefresh: _cubit.load, child: body),
          bottomNavigationBar: footer == null
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: footer,
                  ),
                ),
        );
      },
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.contest, required this.session});

  final ContestSummary contest;
  final ContestCodeSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final rules = [
      l10n.studentCodeRoomRule1,
      l10n.studentCodeRoomRule2,
      l10n.studentCodeRoomRule3,
    ];
    return ListView(
      key: const Key('room_intro'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Wrap(
          spacing: AppSpacing.xxl,
          runSpacing: AppSpacing.md,
          children: [
            if (contest.durationMinutes > 0)
              CodeInlineStat(
                value: '${contest.durationMinutes}',
                unit: l10n.studentCodeRoomMinutes,
                label: l10n.studentCodeRoomDuration,
                big: true,
              ),
            CodeInlineStat(
              value: '${session.problems.length}',
              label: l10n.studentCodeRoomProblems,
              big: true,
            ),
            CodeInlineStat(
              value: '${session.totalPoints}',
              label: l10n.studentCodeRoomMaxScore,
              big: true,
            ),
          ],
        ),
        AppSpacing.vGap24,
        AppSectionTitle(l10n.studentCodeRoomRules),
        for (final r in rules)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: tt.bodyMedium),
                Expanded(child: Text(r, style: tt.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Room extends StatelessWidget {
  const _Room({
    required this.session,
    required this.deadline,
    required this.ended,
    required this.letter,
    required this.onExpired,
    required this.onOpen,
  });

  final ContestCodeSession session;
  final DateTime? deadline;
  final bool ended;
  final String Function(int) letter;
  final VoidCallback onExpired;
  final void Function(int, ContestCodeProblem)? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return ListView(
      key: const Key('room_problems'),
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (ended)
                      Text(
                        session.finished
                            ? l10n.studentCodeRoomFinished
                            : l10n.studentCodeRoomTimeUp,
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: cs.error,
                        ),
                      )
                    else if (deadline != null)
                      CodeCountdown(
                        deadline: deadline!,
                        style: tt.headlineMedium,
                        onExpired: onExpired,
                      ),
                    Text(
                      l10n.studentCodeRoomTimeLeft,
                      style: tt.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              CodeInlineStat(
                value: '${session.score}',
                unit: '/${session.totalPoints}',
                label: l10n.studentCodeRoomScore,
                big: true,
              ),
            ],
          ),
        ),
        AppSectionTitle(l10n.studentCodeRoomProblemList),
        for (final (i, p) in session.problems.indexed) ...[
          if (i > 0) const Divider(height: 1, indent: AppSpacing.lg),
          _ProblemRow(
            letter: letter(i),
            problem: p,
            best: session.bestScore(p.id),
            onTap: onOpen == null ? null : () => onOpen!(i, p),
          ),
        ],
      ],
    );
  }
}

class _ProblemRow extends StatelessWidget {
  const _ProblemRow({
    required this.letter,
    required this.problem,
    required this.best,
    required this.onTap,
  });

  final String letter;
  final ContestCodeProblem problem;
  final int? best;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final solved = best != null && best! >= problem.points;
    final (status, color) = switch (best) {
      null => (l10n.studentCodeRoomNotSubmitted, cs.onSurfaceVariant),
      _ when solved => (l10n.studentCodeRoomSolved, context.tokens.success),
      _ => ('$best/${problem.points}', context.tokens.warningText),
    };
    return InkWell(
      key: Key('room_problem_${problem.id}'),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: solved ? context.tokens.success : cs.outline,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  letter,
                  style: tt.labelLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: solved ? context.tokens.success : cs.onSurface,
                  ),
                ),
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      problem.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.studentCodeRoomProblemMeta(
                        l10n.codeDifficulty(problem.difficulty),
                        problem.points,
                        problem.timeLimitSec,
                        problem.memoryMb,
                      ),
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              AppSpacing.hGap8,
              Text(
                status,
                style: tt.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
