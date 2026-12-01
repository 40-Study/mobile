import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/contests/contest_leaderboard_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/presentation/public_profile/open_public_profile.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'widgets/contest_format.dart';
import 'widgets/contest_status_views.dart';

/// BXH cuộc thi; cần [ContestLeaderboardCubit] trong context.
///
/// Bấm dòng có `user_id` → hồ sơ công khai; ẩn danh (null) chỉ để xem.
class StudentContestLeaderboardScreen extends StatelessWidget {
  const StudentContestLeaderboardScreen({super.key, required this.contest});

  final ContestSummary contest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentContestLeaderboardTitle)),
      body: BlocBuilder<ContestLeaderboardCubit, ContestLeaderboardState>(
        builder: (context, state) {
          final cubit = context.read<ContestLeaderboardCubit>();
          switch (state.status) {
            case ContestLeaderboardStatus.initial:
            case ContestLeaderboardStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case ContestLeaderboardStatus.failure:
              return ContestErrorView(
                title: l10n.studentContestLeaderboardLoadFailed,
                failure: state.failure,
                onRetry: cubit.retry,
              );
            case ContestLeaderboardStatus.success:
              break;
          }
          if (state.entries.isEmpty) {
            return ContestMessageView(
              icon: Icons.leaderboard_outlined,
              message: l10n.studentContestLeaderboardEmpty,
            );
          }
          final showMore = state.hasMore || state.loadMoreFailure != null;
          final rankingLabel = state.finalized
              ? l10n.studentContestLeaderboardFinal
              : l10n.studentContestLeaderboardLive;
          return RefreshIndicator(
            onRefresh: cubit.retry,
            child: ListView.builder(
              padding: AppSpacing.paddingLg,
              itemCount: state.entries.length + 1 + (showMore ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Text(
                      '${contest.title}\n$rankingLabel',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                }
                if (i == state.entries.length + 1) {
                  return _More(state: state);
                }
                return _Row(entry: state.entries[i - 1]);
              },
            ),
          );
        },
      ),
    );
  }
}

class _More extends StatelessWidget {
  const _More({required this.state});

  final ContestLeaderboardState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (state.loadingMore) {
      return const Center(child: CircularProgressIndicator());
    }
    final failure = state.loadMoreFailure;
    return Column(
      children: [
        if (failure != null) Text(ContestFormat.failure(l10n, failure)),
        TextButton(
          key: const Key('contest_leaderboard_more'),
          onPressed: context.read<ContestLeaderboardCubit>().loadMore,
          child: Text(
            failure != null ? l10n.tryAgainButton : l10n.studentContestLoadMore,
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.entry});

  final ContestLeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final name = entry.isMe
        ? '${entry.userName} (${l10n.studentContestYou})'
        : entry.userName;
    final userId = entry.userId;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      color: entry.isMe ? cs.primaryContainer : null,
      child: Semantics(
        hint: userId == null
            ? null
            : l10n.studentContestLeaderboardOpenProfile(entry.userName),
        child: ListTile(
          leading: CircleAvatar(child: Text('${entry.rank}')),
          title: Text(name),
          trailing: userId == null ? null : const Icon(Icons.chevron_right),
          onTap: userId == null
              ? null
              : () => openPublicProfile(context, userId),
          subtitle: Text(
            '${ContestFormat.score(l10n, entry.score)}/'
            '${ContestFormat.score(l10n, entry.totalPoints)} · '
            '${ContestFormat.percent(l10n, entry.percentage)} · '
            '${ContestFormat.seconds(entry.timeSpentSeconds)}',
          ),
        ),
      ),
    );
  }
}
