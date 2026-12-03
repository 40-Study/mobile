import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/bloc/contests/contest_list_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'open_contests.dart';
import 'widgets/contest_format.dart';
import 'widgets/contest_status_views.dart';

/// Danh sách cuộc thi dạng lịch (agenda); cần [ContestListCubit] trong context.
class StudentContestsScreen extends StatelessWidget {
  const StudentContestsScreen({super.key});

  static const tabs = ContestListTab.values;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentContestsTitle)),
      body: Column(
        children: [
          const _FilterChips(),
          Expanded(
            // Vuốt ngang để đổi bộ lọc trước/sau
            child: GestureDetector(
              key: const Key('contest_list_swipe'),
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: (d) => _swipe(context, d),
              child: BlocBuilder<ContestListCubit, ContestListState>(
                builder: _body,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void _swipe(BuildContext context, DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (v.abs() < 300) return;
    final cubit = context.read<ContestListCubit>();
    final i = tabs.indexOf(cubit.state.tab) + (v < 0 ? 1 : -1);
    if (i < 0 || i >= tabs.length) return;
    unawaited(cubit.load(tabs[i]));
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
    final entries = _agenda(l10n, state.items, DateTime.now());
    final showMore = state.hasMore || state.loadMoreFailure != null;
    final refreshFailure = state.failure;
    final list = RefreshIndicator(
      onRefresh: cubit.load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        itemCount: entries.length + (showMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i == entries.length) return _LoadMore(state: state);
          return switch (entries[i]) {
            _DayHeader(:final label) => _DayHeaderView(label: label),
            _NowMarker() => const _NowMarkerView(),
            _Item(:final contest, :final divider) => _AgendaRow(
              contest: contest,
              divider: divider,
              onTap: () async {
                await openContest(context, contest.slug);
                // Quay lại thì tải lại để thấy trạng thái mới
                if (context.mounted) unawaited(cubit.load());
              },
            ),
          };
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

/// 6 bộ lọc trạng thái cũ, dạng chip cuộn ngang.
class _FilterChips extends StatefulWidget {
  const _FilterChips();

  @override
  State<_FilterChips> createState() => _FilterChipsState();
}

class _FilterChipsState extends State<_FilterChips> {
  final _keys = {for (final t in StudentContestsScreen.tabs) t: GlobalKey()};
  ContestListTab? _shown;

  // Cuộn chip đang chọn vào tầm nhìn khi đổi bằng vuốt
  void _reveal(ContestListTab tab) {
    if (_shown == tab) return;
    _shown = tab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _keys[tab]?.currentContext;
      if (ctx == null || !ctx.mounted) return;
      unawaited(
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.5,
          duration: const Duration(milliseconds: 200),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = context.select<ContestListCubit, ContestListTab>(
      (c) => c.state.tab,
    );
    _reveal(selected);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          for (final t in StudentContestsScreen.tabs) ...[
            if (t != StudentContestsScreen.tabs.first) AppSpacing.hGap8,
            ChoiceChip(
              key: _keys[t],
              label: Text(StudentContestsScreen._tabLabel(l10n, t)),
              selected: t == selected,
              showCheckmark: false,
              // Bấm lại bộ lọc đang chọn vẫn tải lại như tab cũ
              onSelected: (_) => context.read<ContestListCubit>().load(t),
            ),
          ],
        ],
      ),
    );
  }
}

// ---- Dựng agenda: sắp diễn ra → BÂY GIỜ → đang diễn ra → đã qua ----

sealed class _Entry {
  const _Entry();
}

class _DayHeader extends _Entry {
  const _DayHeader(this.label);
  final String label;
}

class _NowMarker extends _Entry {
  const _NowMarker();
}

class _Item extends _Entry {
  const _Item(this.contest, {required this.divider});
  final ContestSummary contest;

  /// Có dòng phía trên cùng nhóm → kẻ vạch mảnh.
  final bool divider;
}

List<_Entry> _agenda(
  AppLocalizations l10n,
  List<ContestSummary> items,
  DateTime now,
) {
  final upcoming = items.where((c) => c.phase == ContestPhase.upcoming).toList()
    ..sort((a, b) => a.startTime.compareTo(b.startTime));
  final active = items.where((c) => c.phase == ContestPhase.active).toList()
    ..sort((a, b) => a.endTime.compareTo(b.endTime));
  final past =
      items
          .where(
            (c) =>
                c.phase != ContestPhase.upcoming &&
                c.phase != ContestPhase.active,
          )
          .toList()
        ..sort((a, b) => b.startTime.compareTo(a.startTime));

  final today = DateUtils.dateOnly(now);
  final entries = <_Entry>[];
  DateTime? lastDay;
  var afterHeader = true;
  void header(DateTime day) {
    if (day == lastDay) return;
    lastDay = day;
    afterHeader = true;
    entries.add(_DayHeader(_dayLabel(l10n, day, today)));
  }

  void item(ContestSummary c) {
    entries.add(_Item(c, divider: !afterHeader));
    afterHeader = false;
  }

  for (final c in upcoming) {
    header(DateUtils.dateOnly(c.startTime.toLocal()));
    item(c);
  }
  // Đang diễn ra nằm dưới tiêu đề hôm nay
  if (active.isNotEmpty) header(today);
  if (upcoming.isNotEmpty && (active.isNotEmpty || past.isNotEmpty)) {
    entries.add(const _NowMarker());
    afterHeader = true;
  }
  active.forEach(item);
  for (final c in past) {
    header(DateUtils.dateOnly(c.startTime.toLocal()));
    item(c);
  }
  return entries;
}

String _dayLabel(AppLocalizations l10n, DateTime day, DateTime today) {
  final locale = l10n.localeName;
  final label = day == today
      ? l10n.studentContestAgendaToday(DateFormat.MMMd(locale).format(day))
      : DateFormat.MMMEd(locale).format(day);
  return label.toUpperCase();
}

class _DayHeaderView extends StatelessWidget {
  const _DayHeaderView({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: tt.labelSmall?.copyWith(
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}

/// Vạch đỏ mảnh "BÂY GIỜ".
class _NowMarkerView extends StatelessWidget {
  const _NowMarkerView();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      key: const Key('contest_now_marker'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          _Dot(color: cs.error, size: AppSpacing.sm),
          AppSpacing.hGap4,
          Text(
            AppLocalizations.of(context)!.studentContestNowMarker,
            style: tt.labelSmall?.copyWith(
              color: cs.error,
              fontWeight: FontWeight.w800,
            ),
          ),
          AppSpacing.hGap8,
          Expanded(child: Divider(height: 1, thickness: 1, color: cs.error)),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, this.size = AppSpacing.xs + 2});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// Một cuộc thi trên agenda: cột giờ, tiêu đề, dòng phụ, trạng thái.
class _AgendaRow extends StatelessWidget {
  const _AgendaRow({
    required this.contest,
    required this.divider,
    required this.onTap,
  });

  static const _liveBarWidth = 3.0;
  static const _timeColumnWidth = AppSpacing.xxxl + AppSpacing.md;
  static const _pastOpacity = 0.6;

  final ContestSummary contest;
  final bool divider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final muted = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final live = contest.phase == ContestPhase.active;
    final past = contest.phase.isClosed || contest.phase == ContestPhase.other;
    final locale = l10n.localeName;
    final time = live
        ? l10n.studentContestUntil(
            DateFormat.MMMd(locale).format(contest.endTime.toLocal()),
          )
        : DateFormat.Hm(locale).format(contest.startTime.toLocal());
    final statusColor = switch (contest.phase) {
      ContestPhase.active => cs.error,
      ContestPhase.upcoming => cs.primary,
      ContestPhase.finalized => context.tokens.streak,
      _ => cs.onSurfaceVariant,
    };
    final rank = contest.myParticipation?.rank;
    final status = [
      ContestFormat.phase(l10n, contest.phase),
      if (rank != null) l10n.studentContestPrizeRank(rank),
    ].join(' · ');
    final rest = [
      if (contest.durationMinutes > 0)
        l10n.studentContestDuration(contest.durationMinutes),
      if (contest.type == ContestType.quiz && contest.questionCount > 0)
        l10n.studentContestQuestionCount(contest.questionCount),
      _participants(l10n, contest),
    ];

    Widget row = InkWell(
      onTap: onTap,
      child: Container(
        decoration: live
            ? BoxDecoration(
                border: Border(
                  left: BorderSide(color: cs.error, width: _liveBarWidth),
                ),
              )
            : null,
        padding: EdgeInsets.fromLTRB(
          live ? AppSpacing.sm : 0,
          AppSpacing.md,
          0,
          AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: _timeColumnWidth,
              child: Text(
                time,
                style: tt.labelMedium?.copyWith(
                  color: live ? cs.error : cs.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            AppSpacing.hGap8,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contest.title,
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  AppSpacing.vGap4,
                  // Wrap: tách loại riêng, chữ to vẫn xuống dòng gọn
                  Wrap(
                    children: [
                      Text(
                        ContestFormat.type(l10n, contest.type),
                        style: muted,
                      ),
                      Text(' · ${rest.join(' · ')}', style: muted),
                    ],
                  ),
                  AppSpacing.vGap4,
                  Row(
                    children: [
                      _Dot(color: statusColor),
                      AppSpacing.hGap4,
                      Flexible(
                        child: Text(
                          status,
                          style: tt.labelMedium?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (live) ...[
                    AppSpacing.vGap8,
                    FilledButton(
                      key: Key('contest_enter_${contest.id}'),
                      onPressed: onTap,
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.error,
                        foregroundColor: cs.onError,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                      ),
                      child: Text(l10n.studentContestEnter),
                    ),
                  ],
                ],
              ),
            ),
            if (!live) ...[
              AppSpacing.hGap8,
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ],
        ),
      ),
    );
    if (past) row = Opacity(opacity: _pastOpacity, child: row);
    if (!divider) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, color: cs.outlineVariant),
        row,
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

String _participants(AppLocalizations l10n, ContestSummary c) =>
    c.maxParticipants > 0
    ? l10n.studentContestParticipantsMax(c.participantCount, c.maxParticipants)
    : l10n.studentContestParticipants(c.participantCount);
