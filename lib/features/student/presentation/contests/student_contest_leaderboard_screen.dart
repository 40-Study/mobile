import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/contests/contest_leaderboard_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/presentation/achievement/widgets/tone_chip.dart';
import 'package:study/features/student/presentation/leaderboard/widgets/leaderboard_band.dart';
import 'package:study/features/student/presentation/public_profile/open_public_profile.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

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
    final cs = Theme.of(context).colorScheme;
    final t = context.tokens;
    final band = t.roleBand(AppRole.student, cs);
    final onBand = t.onRoleBand(AppRole.student, cs);
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(l10n.studentContestLeaderboardTitle),
        backgroundColor: band,
        foregroundColor: onBand,
        // Theme titleTextStyle có màu onSurface, override để đọc được trên band
        titleTextStyle: Theme.of(
          context,
        ).appBarTheme.titleTextStyle?.copyWith(color: onBand),
        surfaceTintColor: band,
        scrolledUnderElevation: 0,
        systemOverlayStyle:
            ThemeData.estimateBrightnessForColor(band) == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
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
          final entries = state.entries;
          final showMore = state.hasMore || state.loadMoreFailure != null;
          final rankingLabel = state.finalized
              ? l10n.studentContestLeaderboardFinal
              : l10n.studentContestLeaderboardLive;
          // Bục chỉ khi đủ top 3, ít hơn thì hiện dạng dòng
          final podium = entries.length >= 3
              ? entries.take(3).toList()
              : const <ContestLeaderboardEntry>[];
          final rest = entries.skip(podium.length).toList();
          return RefreshIndicator(
            onRefresh: cubit.retry,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                LeaderboardBand(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: Column(
                          children: [
                            Text(
                              contest.title,
                              textAlign: TextAlign.center,
                              style: tt.titleMedium?.copyWith(
                                color: onBand,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            AppSpacing.vGap8,
                            ToneChip(
                              label: rankingLabel,
                              tone: state.finalized
                                  ? AchTone.success
                                  : AchTone.warning,
                            ),
                          ],
                        ),
                      ),
                      if (podium.isNotEmpty)
                        LeaderboardPodium(
                          slots: [
                            for (final e in podium)
                              PodiumSlot(
                                rank: e.rank,
                                initials: leaderboardInitials(e.userName),
                                caption: _PodiumCaption(entry: e),
                              ),
                          ],
                        )
                      else
                        const SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (entries.isEmpty)
                        ContestMessageView(
                          icon: Icons.leaderboard_outlined,
                          message: l10n.studentContestLeaderboardEmpty,
                        ),
                      for (final e in rest) _Row(entry: e),
                      if (showMore) _More(state: state),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

String _displayName(AppLocalizations l10n, ContestLeaderboardEntry e) =>
    e.isMe ? '${e.userName} (${l10n.studentContestYou})' : e.userName;

String _scoreText(AppLocalizations l10n, ContestLeaderboardEntry e) =>
    '${ContestFormat.score(l10n, e.score)}/'
    '${ContestFormat.score(l10n, e.totalPoints)}';

/// Tên + điểm trên bục.
class _PodiumCaption extends StatelessWidget {
  const _PodiumCaption({required this.entry});

  final ContestLeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final onBand = context.tokens.onRoleBand(AppRole.student, cs);
    final userId = entry.userId;
    return Semantics(
      button: userId != null,
      hint: userId == null
          ? null
          : l10n.studentContestLeaderboardOpenProfile(entry.userName),
      child: InkWell(
        borderRadius: AppRadius.borderMd,
        onTap: userId == null ? null : () => openPublicProfile(context, userId),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _displayName(l10n, entry),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: tt.labelLarge?.copyWith(
                  color: onBand,
                  fontWeight: FontWeight.w800,
                ),
              ),
              AppSpacing.vGap4,
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: onBand.withValues(alpha: 0.16),
                  borderRadius: AppRadius.borderFull,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _scoreText(l10n, entry),
                    style: tt.labelMedium?.copyWith(
                      color: onBand,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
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
        OutlinedButton(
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
    final tt = Theme.of(context).textTheme;
    final userId = entry.userId;
    final me = entry.isMe;
    final fg = me ? cs.onPrimaryContainer : cs.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm - 2),
      child: Semantics(
        hint: userId == null
            ? null
            : l10n.studentContestLeaderboardOpenProfile(entry.userName),
        child: ListTile(
          selected: me,
          selectedColor: fg,
          selectedTileColor: cs.primaryContainer,
          tileColor: cs.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.borderLg,
            side: BorderSide(
              color: me ? cs.primary : cs.outlineVariant,
              width: 1.5,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          leading: SizedBox(
            width: 28,
            child: Text(
              '${entry.rank}',
              textAlign: TextAlign.center,
              style: tt.titleSmall?.copyWith(
                color: me ? fg : cs.onSurfaceVariant,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          title: Text(
            _displayName(l10n, entry),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tt.titleSmall?.copyWith(color: fg),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppProgressBar(
                  value: (entry.percentage ?? 0) / 100,
                  height: 5,
                  color: cs.primary.withValues(alpha: 0.55),
                  trackColor: cs.outlineVariant,
                ),
                AppSpacing.vGap4,
                Text(
                  '${ContestFormat.percent(l10n, entry.percentage)} · '
                  '${ContestFormat.seconds(entry.timeSpentSeconds)}',
                  style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          // Trailing 1 dòng để không tràn khi chữ phóng to
          trailing: Text(
            _scoreText(l10n, entry),
            style: tt.labelLarge?.copyWith(
              color: fg,
              fontWeight: FontWeight.w900,
            ),
          ),
          onTap: userId == null
              ? null
              : () => openPublicProfile(context, userId),
        ),
      ),
    );
  }
}
