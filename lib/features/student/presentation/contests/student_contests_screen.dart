import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/contests/contest_list_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';
import 'package:study/features/student/presentation/achievement/widgets/tone_chip.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'open_contests.dart';
import 'widgets/contest_format.dart';
import 'widgets/contest_status_views.dart';

/// Danh sách cuộc thi; cần [ContestListCubit] trong context.
class StudentContestsScreen extends StatelessWidget {
  const StudentContestsScreen({super.key});

  static const tabs = ContestListTab.values;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: tabs.length,
      initialIndex: tabs.indexOf(context.read<ContestListCubit>().state.tab),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.studentContestsTitle),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            onTap: (i) => context.read<ContestListCubit>().load(tabs[i]),
            tabs: [for (final t in tabs) Tab(text: _tabLabel(l10n, t))],
          ),
        ),
        body: BlocBuilder<ContestListCubit, ContestListState>(builder: _body),
      ),
    );
  }

  static String _tabLabel(AppLocalizations l10n, ContestListTab tab) =>
      switch (tab) {
        ContestListTab.all => l10n.studentContestTabAll,
        ContestListTab.active => l10n.studentContestTabActive,
        ContestListTab.upcoming => l10n.studentContestTabUpcoming,
        ContestListTab.ended => l10n.studentContestTabEnded,
        ContestListTab.finalized => l10n.studentContestTabFinalized,
        ContestListTab.mine => l10n.studentContestTabMine,
      };

  Widget _body(BuildContext context, ContestListState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ContestListCubit>();
    switch (state.status) {
      case ContestListStatus.initial:
        return const Center(child: CircularProgressIndicator());
      case ContestListStatus.loading:
        // Refresh cùng tab: vẫn hiện danh sách cũ
        if (state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
      case ContestListStatus.failure:
        return ContestErrorView(
          title: l10n.studentContestLoadFailed,
          failure: state.failure,
          onRetry: cubit.retry,
        );
      case ContestListStatus.success:
        break;
    }
    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: cubit.load,
        child: ListView(
          children: [
            const SizedBox(height: AppSpacing.hero),
            ContestMessageView(
              icon: Icons.emoji_events_outlined,
              message: switch (state.tab) {
                ContestListTab.mine => l10n.studentContestEmptyMine,
                ContestListTab.all => l10n.studentContestEmpty,
                _ => l10n.studentContestEmptyFiltered,
              },
            ),
          ],
        ),
      );
    }
    final showMore = state.hasMore || state.loadMoreFailure != null;
    final refreshFailure = state.failure;
    final list = RefreshIndicator(
      onRefresh: cubit.load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        itemCount: state.items.length + (showMore ? 1 : 0),
        separatorBuilder: (context, _) => Divider(
          height: 1,
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
        itemBuilder: (context, i) {
          if (i == state.items.length) return _LoadMore(state: state);
          return ContestCard(
            contest: state.items[i],
            onTap: () async {
              await openContest(context, state.items[i].slug);
              // Quay lại thì tải lại để thấy trạng thái mới
              if (context.mounted) unawaited(cubit.load());
            },
          );
        },
      ),
    );
    if (refreshFailure == null) return list;
    return Column(
      children: [
        ContestInlineError(failure: refreshFailure, onRetry: cubit.retry),
        Expanded(child: list),
      ],
    );
  }
}

class _LoadMore extends StatelessWidget {
  const _LoadMore({required this.state});

  final ContestListState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final failure = state.loadMoreFailure;
    if (state.loadingMore) {
      return const Center(child: CircularProgressIndicator());
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        children: [
          if (failure != null)
            Text(
              ContestFormat.failure(l10n, failure),
              textAlign: TextAlign.center,
            ),
          OutlinedButton(
            key: const Key('contest_load_more'),
            onPressed: context.read<ContestListCubit>().loadMore,
            child: Text(
              failure != null
                  ? l10n.tryAgainButton
                  : l10n.studentContestLoadMore,
            ),
          ),
        ],
      ),
    );
  }
}

/// Cuộc thi trong danh sách: dòng phẳng (chip trạng thái + loại, thời gian).
class ContestCard extends StatelessWidget {
  const ContestCard({super.key, required this.contest, required this.onTap});

  final ContestSummary contest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final muted = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final (icon, tone) = contest.type == ContestType.coding
        ? (Icons.computer_rounded, AchTone.neutral)
        : switch (contest.phase) {
            ContestPhase.active => (
              Icons.emoji_events_rounded,
              AchTone.warning,
            ),
            ContestPhase.upcoming => (Icons.event_rounded, AchTone.primary),
            ContestPhase.finalized => (
              Icons.emoji_events_rounded,
              AchTone.warning,
            ),
            _ => (Icons.emoji_events_outlined, AchTone.neutral),
          };
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ToneIcon(icon, tone: tone),
            AppSpacing.hGap12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contest.title,
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  AppSpacing.vGap4,
                  Text(
                    l10n.studentContestStartsAt(
                      ContestFormat.dateTime(l10n, contest.startTime),
                    ),
                    style: muted,
                  ),
                  Text(
                    l10n.studentContestEndsAt(
                      ContestFormat.dateTime(l10n, contest.endTime),
                    ),
                    style: muted,
                  ),
                  Text(
                    [
                      if (contest.durationMinutes > 0)
                        l10n.studentContestDuration(contest.durationMinutes),
                      if (contest.type == ContestType.quiz &&
                          contest.questionCount > 0)
                        l10n.studentContestQuestionCount(contest.questionCount),
                      _participants(l10n, contest),
                    ].join(' · '),
                    style: muted,
                  ),
                  AppSpacing.vGap8,
                  Wrap(
                    spacing: AppSpacing.xs + 2,
                    runSpacing: AppSpacing.xs,
                    children: [
                      ContestChip(
                        label: ContestFormat.phase(l10n, contest.phase),
                        highlight: contest.phase == ContestPhase.active,
                      ),
                      ContestChip(
                        label: ContestFormat.type(l10n, contest.type),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

String _participants(AppLocalizations l10n, ContestSummary c) =>
    c.maxParticipants > 0
    ? l10n.studentContestParticipantsMax(c.participantCount, c.maxParticipants)
    : l10n.studentContestParticipants(c.participantCount);
