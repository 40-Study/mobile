import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/contests/contest_detail_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/presentation/achievement/widgets/tone_chip.dart';
import 'package:study/features/student/presentation/code_editor/open_code_editor.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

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
          final cta = _ContestCta(detail: detail, joining: state.joining);
          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: context.read<ContestDetailCubit>().refresh,
                  child: _DetailBody(detail: detail, notes: cta.notes(context)),
                ),
              ),
              ?cta.footer(context),
            ],
          );
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.detail, required this.notes});

  final ContestDetail detail;

  /// Thông báo trạng thái (đặt ngay dưới đầu màn).
  final List<Widget> notes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final c = detail.summary;
    final minPercent = detail.certificateMinPercentage;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: [
        // Thông báo trạng thái lên đầu để luôn thấy ngay
        for (final note in notes) ...[note, AppSpacing.vGap12],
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
          style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        if (c.courseTitle != null) ...[
          AppSpacing.vGap4,
          Text(
            l10n.studentContestCourse(c.courseTitle!),
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
        AppSpacing.vGap16,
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
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    l10n.studentContestCertificateMin(
                      ContestFormat.percent(l10n, minPercent),
                    ),
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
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
    final cs = Theme.of(context).colorScheme;
    // Mục phẳng, kẻ mảnh phía trên
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          AppSpacing.vGap8,
          DefaultTextStyle.merge(
            style: Theme.of(context).textTheme.bodyMedium,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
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
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToneIcon(
            Icons.emoji_events_rounded,
            tone: prize.rankFrom <= 3 ? AchTone.warning : AchTone.neutral,
            size: 32,
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text([rank, ...parts].join(' · ')),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hành động chính, theo viewer server trả (không tự suy quyền).
/// Tách 2 phần: thông báo trạng thái (đầu màn) và nút (đáy cố định).
class _ContestCta {
  const _ContestCta({required this.detail, required this.joining});

  final ContestDetail detail;
  final bool joining;

  (List<Widget>, List<Widget>) _parts(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = detail.summary;
    final mine = detail.myParticipation;
    final cubit = context.read<ContestDetailCubit>();

    Future<void> afterReturn(Future<void> nav) async {
      await nav;
      if (context.mounted) unawaited(cubit.refresh());
    }

    final notes = <Widget>[];
    final buttons = <Widget>[];
    final coding = c.type == ContestType.coding;
    if (coding &&
        mine != null &&
        mine.attemptStatus != ContestAttemptStatus.notStarted) {
      // Coding: phòng thi hiện cả đang làm lẫn điểm sau khi kết thúc
      buttons.add(
        AppButton(
          key: const Key('contest_code_room'),
          label: l10n.studentCodeRoomEnter,
          icon: Icons.code_rounded,
          onPressed: () => afterReturn(openCodeContestRoom(context, c)),
        ),
      );
    } else if (mine != null) {
      switch (mine.attemptStatus) {
        case ContestAttemptStatus.submitted:
          buttons.add(
            AppButton(
              key: const Key('contest_view_result'),
              label: l10n.studentContestViewResult,
              onPressed: () => openContestResult(context, c),
            ),
          );
          if (mine.award?.certificateNumber != null) {
            buttons.add(
              AppButton(
                key: const Key('contest_view_certificate'),
                label: l10n.studentContestViewCertificate,
                icon: Icons.workspace_premium_outlined,
                variant: AppButtonVariant.secondary,
                onPressed: () => openContestCertificate(context, c),
              ),
            );
          }
        case ContestAttemptStatus.expired:
          notes.add(
            _Info(
              icon: Icons.timer_off_outlined,
              text: l10n.studentContestExpiredInfo,
              warning: true,
            ),
          );
        case ContestAttemptStatus.inProgress:
          buttons.add(
            AppButton(
              key: const Key('contest_continue'),
              label: l10n.studentContestContinue,
              icon: Icons.play_arrow_rounded,
              onPressed: () =>
                  afterReturn(openContestPlay(context, c, resume: true)),
            ),
          );
        case ContestAttemptStatus.notStarted:
          switch (c.phase) {
            case ContestPhase.upcoming:
              notes.add(
                _Info(
                  icon: Icons.event_available_outlined,
                  text: l10n.studentContestRegisteredUpcoming(
                    ContestFormat.dateTime(l10n, c.startTime),
                  ),
                ),
              );
            case ContestPhase.active:
              buttons.add(
                AppButton(
                  key: const Key('contest_start'),
                  label: coding
                      ? l10n.studentCodeRoomEnter
                      : l10n.studentContestStart,
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => afterReturn(
                    coding
                        ? openCodeContestRoom(context, c)
                        : openContestPlay(context, c, resume: false),
                  ),
                ),
              );
            default:
              notes.add(
                _Info(
                  icon: Icons.info_outline,
                  text: l10n.studentContestRegisteredMissed,
                  warning: true,
                ),
              );
          }
      }
    } else if (detail.canJoin) {
      buttons.add(
        AppButton(
          key: const Key('contest_join'),
          label: l10n.studentContestJoin,
          loading: joining,
          onPressed: joining ? null : cubit.join,
        ),
      );
    } else {
      notes.add(
        _Info(
          icon: Icons.info_outline,
          text: ContestFormat.joinBlock(l10n, detail.joinBlockReason),
          warning: true,
        ),
      );
    }

    final showLeaderboard =
        c.phase.isClosed ||
        (c.type == ContestType.coding && c.phase == ContestPhase.active);
    if (showLeaderboard) {
      buttons.add(
        AppButton(
          key: const Key('contest_leaderboard'),
          label: l10n.studentContestViewLeaderboard,
          icon: Icons.leaderboard_outlined,
          variant: AppButtonVariant.secondary,
          onPressed: () => openContestLeaderboard(context, c),
        ),
      );
    }
    return (notes, buttons);
  }

  List<Widget> notes(BuildContext context) => _parts(context).$1;

  /// Đáy cố định chứa nút theo trạng thái; không có nút → null.
  Widget? footer(BuildContext context) {
    final buttons = _parts(context).$2;
    if (buttons.isEmpty) return null;
    final cs = Theme.of(context).colorScheme;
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
              for (var i = 0; i < buttons.length; i++) ...[
                if (i > 0) AppSpacing.vGap8,
                buttons[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text, this.warning = false});

  final IconData icon;
  final String text;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = context.tokens;
    final bg = warning ? t.streakContainer : cs.primaryContainer;
    final fg = warning ? t.streak : cs.onPrimaryContainer;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: AppSpacing.paddingMd,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: AppIconSize.md, color: fg),
            AppSpacing.hGap8,
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: warning ? cs.onSurface : fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
