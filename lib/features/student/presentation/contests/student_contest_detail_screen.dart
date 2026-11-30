import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/contests/contest_detail_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'open_contests.dart';
import 'widgets/contest_format.dart';
import 'widgets/contest_status_views.dart';

/// Chi tiết cuộc thi; cần [ContestDetailCubit] trong context.
class StudentContestDetailScreen extends StatelessWidget {
  const StudentContestDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentContestDetailTitle)),
      body: BlocConsumer<ContestDetailCubit, ContestDetailState>(
        listenWhen: (a, b) =>
            b.joinFailure != null && a.joinFailure != b.joinFailure,
        listener: (context, state) {
          final f = state.joinFailure;
          if (f == null) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l10n.studentContestJoinFailed(ContestFormat.failure(l10n, f)),
              ),
            ),
          );
        },
        builder: (context, state) {
          final detail = state.detail;
          if (detail == null) {
            if (state.status == ContestDetailStatus.failure) {
              return ContestErrorView(
                title: l10n.studentContestLoadFailed,
                failure: state.failure,
                onRetry: context.read<ContestDetailCubit>().refresh,
              );
            }
            return const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: context.read<ContestDetailCubit>().refresh,
            child: _DetailBody(detail: detail, joining: state.joining),
          );
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.detail, required this.joining});

  final ContestDetail detail;
  final bool joining;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final c = detail.summary;
    final minPercent = detail.certificateMinPercentage;
    return ListView(
      padding: AppSpacing.paddingLg,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            ContestChip(
              label: ContestFormat.phase(l10n, c.phase),
              highlight: c.phase == ContestPhase.active,
            ),
            ContestChip(label: ContestFormat.type(l10n, c.type)),
          ],
        ),
        AppSpacing.vGap8,
        Text(
          c.title,
          style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (c.courseTitle != null) ...[
          AppSpacing.vGap4,
          Text(l10n.studentContestCourse(c.courseTitle!), style: tt.bodySmall),
        ],
        AppSpacing.vGap16,
        _ContestCta(detail: detail, joining: joining),
        AppSpacing.vGap24,
        _Section(
          title: l10n.studentContestSchedule,
          children: [
            Text(
              l10n.studentContestStartsAt(
                ContestFormat.dateTime(l10n, c.startTime),
              ),
            ),
            Text(
              l10n.studentContestEndsAt(
                ContestFormat.dateTime(l10n, c.endTime),
              ),
            ),
            if (c.durationMinutes > 0)
              Text(l10n.studentContestDuration(c.durationMinutes)),
            if (c.type == ContestType.quiz && c.questionCount > 0)
              Text(l10n.studentContestQuestionCount(c.questionCount)),
            Text(
              c.maxParticipants > 0
                  ? l10n.studentContestParticipantsMax(
                      c.participantCount,
                      c.maxParticipants,
                    )
                  : l10n.studentContestParticipants(c.participantCount),
            ),
          ],
        ),
        if (c.description != null)
          _Section(
            title: l10n.studentContestDescription,
            children: [Text(c.description!)],
          ),
        if (c.prizes.isNotEmpty || minPercent != null)
          _Section(
            title: l10n.studentContestPrizes,
            children: [
              for (final p in c.prizes) _PrizeRow(prize: p),
              if (minPercent != null)
                Text(
                  l10n.studentContestCertificateMin(
                    ContestFormat.percent(l10n, minPercent),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          AppSpacing.vGap8,
          ...children,
        ],
      ),
    );
  }
}

class _PrizeRow extends StatelessWidget {
  const _PrizeRow({required this.prize});

  final ContestPrize prize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rank = prize.rankFrom == prize.rankTo
        ? l10n.studentContestPrizeRank(prize.rankFrom)
        : l10n.studentContestPrizeRankRange(prize.rankFrom, prize.rankTo);
    final parts = [
      if (prize.grantCertificate) l10n.studentContestPrizeCertificate,
      if (prize.voucher != null)
        l10n.studentContestPrizeVoucher(prize.voucher!.name),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.emoji_events_outlined, size: 18),
          AppSpacing.hGap8,
          Expanded(child: Text([rank, ...parts].join(' · '))),
        ],
      ),
    );
  }
}

/// Hành động chính, theo viewer server trả (không tự suy quyền).
class _ContestCta extends StatelessWidget {
  const _ContestCta({required this.detail, required this.joining});

  final ContestDetail detail;
  final bool joining;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = detail.summary;
    final mine = detail.myParticipation;
    final cubit = context.read<ContestDetailCubit>();
    final showLeaderboard =
        c.phase.isClosed ||
        (c.type == ContestType.coding && c.phase == ContestPhase.active);
    final leaderboard = showLeaderboard
        ? OutlinedButton.icon(
            key: const Key('contest_leaderboard'),
            onPressed: () => openContestLeaderboard(context, c),
            icon: const Icon(Icons.leaderboard_outlined),
            label: Text(l10n.studentContestViewLeaderboard),
          )
        : null;

    Future<void> afterReturn(Future<void> nav) async {
      await nav;
      if (context.mounted) unawaited(cubit.refresh());
    }

    final List<Widget> actions;
    if (c.type == ContestType.coding) {
      // Coding contest: không mở form trên mobile
      actions = [
        _Info(
          icon: Icons.computer_outlined,
          text: l10n.studentContestCodingOnWeb,
        ),
      ];
    } else if (mine != null) {
      actions = switch (mine.attemptStatus) {
        ContestAttemptStatus.submitted => [
          FilledButton(
            key: const Key('contest_view_result'),
            onPressed: () => openContestResult(context, c),
            child: Text(l10n.studentContestViewResult),
          ),
          if (mine.award?.certificateNumber != null)
            OutlinedButton.icon(
              key: const Key('contest_view_certificate'),
              onPressed: () => openContestCertificate(context, c),
              icon: const Icon(Icons.workspace_premium_outlined),
              label: Text(l10n.studentContestViewCertificate),
            ),
        ],
        ContestAttemptStatus.expired => [
          _Info(
            icon: Icons.timer_off_outlined,
            text: l10n.studentContestExpiredInfo,
          ),
        ],
        ContestAttemptStatus.inProgress => [
          FilledButton(
            key: const Key('contest_continue'),
            onPressed: () =>
                afterReturn(openContestPlay(context, c, resume: true)),
            child: Text(l10n.studentContestContinue),
          ),
        ],
        ContestAttemptStatus.notStarted => switch (c.phase) {
          ContestPhase.upcoming => [
            _Info(
              icon: Icons.event_available_outlined,
              text: l10n.studentContestRegisteredUpcoming(
                ContestFormat.dateTime(l10n, c.startTime),
              ),
            ),
          ],
          ContestPhase.active => [
            FilledButton(
              key: const Key('contest_start'),
              onPressed: () =>
                  afterReturn(openContestPlay(context, c, resume: false)),
              child: Text(l10n.studentContestStart),
            ),
          ],
          _ => [
            _Info(
              icon: Icons.info_outline,
              text: l10n.studentContestRegisteredMissed,
            ),
          ],
        },
      };
    } else if (detail.canJoin) {
      actions = [
        FilledButton(
          key: const Key('contest_join'),
          onPressed: joining ? null : cubit.join,
          child: joining
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.studentContestJoin),
        ),
      ];
    } else {
      actions = [
        _Info(
          icon: Icons.info_outline,
          text: ContestFormat.joinBlock(l10n, detail.joinBlockReason),
        ),
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final a in actions) ...[a, AppSpacing.vGap8],
        ?leaderboard,
      ],
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: cs.onSurfaceVariant),
          AppSpacing.hGap8,
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
