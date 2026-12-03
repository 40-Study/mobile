import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/leaderboard/leaderboard_cubit.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_models.dart';
import 'package:study/features/student/presentation/public_profile/open_public_profile.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';

import 'widgets/leaderboard_band.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final t = context.tokens;
    final band = t.roleBand(AppRole.student, cs);
    final onBand = t.onRoleBand(AppRole.student, cs);
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(l10n.studentLeaderboardTitle),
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
      body: BlocBuilder<LeaderboardCubit, LeaderboardState>(
        builder: (context, state) {
          final cubit = context.read<LeaderboardCubit>();
          final loading =
              state.status == LeaderboardStatus.loading ||
              state.status == LeaderboardStatus.initial;
          final showPodium =
              !loading && state.failure == null && state.entries.isNotEmpty;
          // Bục chỉ dành cho người có điểm; 0 điểm xuống danh sách
          final podium = showPodium
              ? state.entries.take(3).where((e) => e.points > 0).toList()
              : const <LeaderboardEntry>[];
          final rest = showPodium
              ? state.entries.skip(podium.length).toList()
              : const <LeaderboardEntry>[];
          final top = state.entries.isEmpty ? 1 : state.entries.first.points;
          final showMyBar =
              !loading &&
              state.myRankFailure == null &&
              (state.classId.isEmpty || state.failure == null);

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: cubit.load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    children: [
                      LeaderboardBand(
                        child: Column(
                          children: [
                            _Filters(state: state),
                            if (podium.isNotEmpty)
                              LeaderboardPodium(
                                slots: [
                                  for (final e in podium)
                                    PodiumSlot(
                                      rank: e.rank,
                                      initials: leaderboardInitials(
                                        e.displayName,
                                        anonymous: e.userId == null,
                                      ),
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
                          0,
                          AppSpacing.md,
                          AppSpacing.xl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (loading)
                              const Padding(
                                padding: AppSpacing.paddingXl,
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else ...[
                              if (state.classesFailure case final failure?)
                                _FailureNotice(
                                  title: l10n.studentLeaderboardClassesError,
                                  failure: failure,
                                  onRetry: cubit.load,
                                  compact: true,
                                ),
                              if (state.myRankFailure case final failure?)
                                _FailureNotice(
                                  title: l10n.studentLeaderboardMyRankError,
                                  failure: failure,
                                  onRetry: cubit.load,
                                  compact: true,
                                ),
                              if (state.failure case final failure?)
                                _FailureNotice(
                                  failure: failure,
                                  onRetry: cubit.load,
                                )
                              else if (state.entries.isEmpty)
                                AppStateView(
                                  icon: Icons.leaderboard_outlined,
                                  title: l10n.studentLeaderboardEmpty,
                                )
                              else ...[
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: Text(
                                    l10n.studentLeaderboardTopLimit,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: cs.onSurfaceVariant),
                                  ),
                                ),
                                for (final entry in rest)
                                  _EntryRow(
                                    entry: entry,
                                    ratio: top <= 0 ? 0 : entry.points / top,
                                  ),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (showMyBar) _MyRankBar(state: state),
            ],
          );
        },
      ),
    );
  }
}

/// Kỳ (Tuần/Tháng/Toàn thời gian) + phạm vi ngay trên dải màu.
class _Filters extends StatelessWidget {
  const _Filters({required this.state});

  final LeaderboardState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final onBand = context.tokens.onRoleBand(AppRole.student, cs);
    final tint = onBand.withValues(alpha: 0.16);
    final cubit = context.read<LeaderboardCubit>();

    final period = DecoratedBox(
      decoration: BoxDecoration(color: tint, borderRadius: AppRadius.borderMd),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            for (final p in LeaderboardPeriod.values)
              Expanded(
                child: Semantics(
                  selected: state.period == p,
                  button: true,
                  child: Material(
                    color: state.period == p ? cs.surface : Colors.transparent,
                    borderRadius: AppRadius.borderSm,
                    child: InkWell(
                      borderRadius: AppRadius.borderSm,
                      onTap: () => cubit.selectPeriod(p),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 40),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                              vertical: AppSpacing.xs,
                            ),
                            child: Text(
                              switch (p) {
                                LeaderboardPeriod.weekly =>
                                  l10n.studentLeaderboardWeekly,
                                LeaderboardPeriod.monthly =>
                                  l10n.studentLeaderboardMonthly,
                                LeaderboardPeriod.allTime =>
                                  l10n.studentLeaderboardAllTime,
                              },
                              textAlign: TextAlign.center,
                              style: tt.labelLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: state.period == p
                                    ? cs.onSurface
                                    : onBand.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    String scopeName(String id) => id.isEmpty
        ? l10n.studentLeaderboardGlobal
        : state.classes
                  .where((c) => c.id == id)
                  .map((c) => c.name)
                  .firstOrNull ??
              l10n.studentLeaderboardGlobal;
    final ids = ['', for (final c in state.classes) c.id];

    final scope = DropdownButtonFormField<String>(
      key: ValueKey(state.classId),
      initialValue: state.classId,
      isExpanded: true,
      iconEnabledColor: onBand,
      dropdownColor: cs.surfaceContainerHigh,
      borderRadius: AppRadius.borderMd,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: tint,
        prefixIcon: Icon(Icons.groups_rounded, color: onBand, size: 18),
        prefixIconConstraints: const BoxConstraints(minWidth: 36),
        hintText: l10n.studentLeaderboardScope,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadius.borderMd,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.borderMd,
          borderSide: BorderSide.none,
        ),
      ),
      selectedItemBuilder: (context) => [
        for (final id in ids)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              scopeName(id),
              overflow: TextOverflow.ellipsis,
              style: tt.labelLarge?.copyWith(
                color: onBand,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
      items: [
        DropdownMenuItem(value: '', child: Text(l10n.studentLeaderboardGlobal)),
        for (final item in state.classes)
          DropdownMenuItem(
            value: item.id,
            child: Text(item.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (id) {
        if (id != null) cubit.selectClass(id);
      },
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [period, AppSpacing.vGap8, scope],
      ),
    );
  }
}

/// Tên + điểm trên bục (ListTile để giữ hành vi chạm như danh sách).
class _PodiumCaption extends StatelessWidget {
  const _PodiumCaption({required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final onBand = context.tokens.onRoleBand(AppRole.student, cs);
    final name = entry.userId == null
        ? l10n.studentLeaderboardAnonymous
        : entry.displayName;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      visualDensity: VisualDensity.compact,
      minVerticalPadding: 0,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
      textColor: onBand,
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: tt.labelLarge?.copyWith(
          color: onBand,
          fontWeight: FontWeight.w800,
        ),
      ),
      subtitle: Center(
        child: Container(
          margin: const EdgeInsets.only(top: AppSpacing.xs),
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
              l10n.studentLeaderboardPointsCount(entry.points),
              maxLines: 1,
              style: tt.labelMedium?.copyWith(
                color: onBand,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
      onTap: entry.canOpenProfile
          ? () => openPublicProfile(context, entry.userId!)
          : null,
    );
  }
}

/// Dòng từ hạng 4: số hạng, avatar, tên + thanh điểm so với hạng 1.
class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry, required this.ratio});

  final LeaderboardEntry entry;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final anonymous = entry.userId == null;
    final name = anonymous
        ? l10n.studentLeaderboardAnonymous
        : entry.displayName;
    final me = entry.isMe;
    final fg = me ? cs.onPrimaryContainer : cs.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm - 2),
      // Material riêng để tileColor/border vẽ đúng chỗ, không lệch lên dòng trên
      child: Material(
        type: MaterialType.transparency,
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
          horizontalTitleGap: AppSpacing.md,
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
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
              AppSpacing.hGap8,
              CircleAvatar(
                radius: 16,
                backgroundColor: anonymous
                    ? cs.surfaceContainerHighest
                    : cs.secondaryContainer,
                foregroundColor: anonymous
                    ? cs.onSurfaceVariant
                    : cs.onSecondaryContainer,
                child: Text(
                  leaderboardInitials(entry.displayName, anonymous: anonymous),
                  textScaler: TextScaler.noScaling,
                  style: tt.labelSmall?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          title: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tt.titleSmall?.copyWith(color: fg),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: AppProgressBar(
              value: ratio,
              height: 5,
              color: cs.primary.withValues(alpha: 0.55),
              trackColor: cs.outlineVariant,
            ),
          ),
          trailing: Text(
            l10n.studentLeaderboardPointsCount(entry.points),
            style: tt.labelLarge?.copyWith(
              color: fg,
              fontWeight: FontWeight.w900,
            ),
          ),
          onTap: entry.canOpenProfile
              ? () => openPublicProfile(context, entry.userId!)
              : null,
        ),
      ),
    );
  }
}

/// "Hạng của tôi" dính đáy.
class _MyRankBar extends StatelessWidget {
  const _MyRankBar({required this.state});

  final LeaderboardState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final me = state.myEntry;
    final ranked = me != null;
    return Material(
      color: cs.surfaceContainerLowest,
      elevation: 6,
      shadowColor: cs.shadow.withValues(alpha: 0.3),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: ranked ? cs.primary : cs.surfaceContainerHighest,
                  borderRadius: AppRadius.borderMd,
                  border: ranked
                      ? Border(
                          bottom: BorderSide(
                            color: context.tokens.primaryLip,
                            width: 3,
                          ),
                        )
                      : null,
                ),
                child: FittedBox(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (ranked)
                        Text(
                          l10n.studentLeaderboardRankShort,
                          style: tt.labelSmall?.copyWith(
                            color: cs.onPrimary.withValues(alpha: 0.85),
                          ),
                        ),
                      Text(
                        ranked ? '${me.rank}' : '–',
                        style: tt.titleMedium?.copyWith(
                          color: ranked ? cs.onPrimary : cs.onSurfaceVariant,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      ranked
                          ? l10n.studentLeaderboardPointsCount(me.points)
                          : l10n.studentLeaderboardMyRank,
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      ranked
                          ? '${l10n.studentLeaderboardMyRank} · '
                                '${l10n.studentLeaderboardRank(me.rank)}'
                          : state.classId.isEmpty
                          ? l10n.studentLeaderboardUnranked
                          : l10n.studentLeaderboardClassUnranked,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FailureNotice extends StatelessWidget {
  const _FailureNotice({
    required this.failure,
    required this.onRetry,
    this.title,
    this.compact = false,
  });

  final Failure failure;
  final Future<void> Function() onRetry;
  final String? title;

  /// Lỗi phụ (lớp / hạng của tôi): dòng gọn thay vì khối lớn.
  final bool compact;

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
    if (compact) {
      return AppListRow(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        leading: AppIconBadge(
          Icons.error_outline_rounded,
          color: Theme.of(context).colorScheme.onErrorContainer,
          background: Theme.of(context).colorScheme.errorContainer,
        ),
        title: title ?? text,
        subtitle: title == null ? null : text,
        trailing: TextButton(
          onPressed: onRetry,
          child: Text(l10n.tryAgainButton),
        ),
      );
    }
    return AppStateView(
      icon: Icons.error_outline_rounded,
      title: title ?? text,
      message: title == null ? null : text,
      actionLabel: l10n.tryAgainButton,
      onAction: onRetry,
      isError: true,
    );
  }
}
