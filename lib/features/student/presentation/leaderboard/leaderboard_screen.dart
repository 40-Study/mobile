import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/leaderboard/leaderboard_cubit.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_models.dart';
import 'package:study/features/student/presentation/public_profile/open_public_profile.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentLeaderboardTitle)),
      body: BlocBuilder<LeaderboardCubit, LeaderboardState>(
        builder: (context, state) {
          final cubit = context.read<LeaderboardCubit>();
          final myEntry = state.myEntry;
          final myRank = myEntry == null
              ? null
              : l10n.studentLeaderboardRank(myEntry.rank);
          final myPoints = myEntry == null
              ? null
              : l10n.studentLeaderboardPointsCount(myEntry.points);
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<String>(
                  key: ValueKey(state.classId),
                  initialValue: state.classId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.studentLeaderboardScope,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: '',
                      child: Text(l10n.studentLeaderboardGlobal),
                    ),
                    for (final item in state.classes)
                      DropdownMenuItem(
                        value: item.id,
                        child: Text(item.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (id) {
                    if (id != null) cubit.selectClass(id);
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final period in LeaderboardPeriod.values)
                      ChoiceChip(
                        label: Text(switch (period) {
                          LeaderboardPeriod.weekly =>
                            l10n.studentLeaderboardWeekly,
                          LeaderboardPeriod.monthly =>
                            l10n.studentLeaderboardMonthly,
                          LeaderboardPeriod.allTime =>
                            l10n.studentLeaderboardAllTime,
                        }),
                        selected: state.period == period,
                        onSelected: (_) => cubit.selectPeriod(period),
                      ),
                  ],
                ),
                if (state.status == LeaderboardStatus.loading ||
                    state.status == LeaderboardStatus.initial)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  if (state.classesFailure case final failure?)
                    _FailureNotice(
                      title: l10n.studentLeaderboardClassesError,
                      failure: failure,
                      onRetry: cubit.load,
                    ),
                  if (state.myRankFailure == null &&
                      (state.classId.isEmpty || state.failure == null))
                    Card(
                      child: ListTile(
                        title: Text(l10n.studentLeaderboardMyRank),
                        subtitle: myEntry != null
                            ? Text('$myRank · $myPoints')
                            : Text(
                                state.classId.isEmpty
                                    ? l10n.studentLeaderboardUnranked
                                    : l10n.studentLeaderboardClassUnranked,
                              ),
                      ),
                    ),
                  if (state.myRankFailure case final failure?)
                    _FailureNotice(
                      title: l10n.studentLeaderboardMyRankError,
                      failure: failure,
                      onRetry: cubit.load,
                    ),
                  if (state.failure case final failure?)
                    _FailureNotice(failure: failure, onRetry: cubit.load)
                  else if (state.entries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(l10n.studentLeaderboardEmpty),
                    )
                  else ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(l10n.studentLeaderboardTopLimit),
                    ),
                    for (final entry in state.entries)
                      ListTile(
                        leading: Text(l10n.studentLeaderboardRank(entry.rank)),
                        title: Text(
                          entry.userId == null
                              ? l10n.studentLeaderboardAnonymous
                              : entry.displayName,
                        ),
                        subtitle: Text(
                          l10n.studentLeaderboardPointsCount(entry.points),
                        ),
                        selected: entry.isMe,
                        trailing: entry.canOpenProfile
                            ? const Icon(Icons.chevron_right)
                            : null,
                        onTap: entry.canOpenProfile
                            ? () => openPublicProfile(context, entry.userId!)
                            : null,
                      ),
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FailureNotice extends StatelessWidget {
  const _FailureNotice({
    required this.failure,
    required this.onRetry,
    this.title,
  });

  final Failure failure;
  final Future<void> Function() onRetry;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = switch (failure) {
      NetworkFailure() => networkFailureText(l10n, failure as NetworkFailure),
      UnauthorizedFailure() => l10n.studentSessionExpired,
      ServerFailure(statusCode: 403 || 404) =>
        l10n.studentLeaderboardUnavailable,
      _ => l10n.errorUnknown,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          if (title != null) Text(title!),
          Text(text),
          TextButton(onPressed: onRetry, child: Text(l10n.tryAgainButton)),
        ],
      ),
    );
  }
}
