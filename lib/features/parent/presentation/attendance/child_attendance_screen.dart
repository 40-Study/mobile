import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/attendance/child_attendance_cubit.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Mở màn điểm danh của con.
Future<void> openChildAttendance(
  BuildContext context,
  String childId, {
  String? childName,
}) => Navigator.of(context).push<void>(
  MaterialPageRoute<void>(
    builder: (_) =>
        ChildAttendanceScreen(childId: childId, childName: childName),
  ),
);

class ChildAttendanceScreen extends StatelessWidget {
  const ChildAttendanceScreen({
    super.key,
    required this.childId,
    this.childName,
    this.repository,
  });

  final String childId;
  final String? childName;

  /// Inject cho test; mặc định lấy từ DI.
  final ChildAttendanceRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChildAttendanceCubit(
        repository ?? diContainer<ChildAttendanceRepository>(),
        childId: childId,
      )..load(),
      child: _ChildAttendanceView(childName: childName),
    );
  }
}

class _ChildAttendanceView extends StatelessWidget {
  const _ChildAttendanceView({this.childName});

  final String? childName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = childName;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          name == null || name.isEmpty
              ? l10n.parentP2AttendanceTitle
              : '${l10n.parentP2AttendanceTitle} · $name',
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: BlocBuilder<ChildAttendanceCubit, ChildAttendanceState>(
        builder: (context, state) {
          final cubit = context.read<ChildAttendanceCubit>();
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: _children(context, state, cubit, l10n),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _children(
    BuildContext context,
    ChildAttendanceState state,
    ChildAttendanceCubit cubit,
    AppLocalizations l10n,
  ) {
    if (state.isLoading && state.records.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    final failure = state.failure;
    if (state.status == ChildAttendanceLoadStatus.failure &&
        failure != null &&
        state.records.isEmpty) {
      return [
        ChildRecordsError(
          message: childRecordsFailureText(l10n, failure),
          onRetry: cubit.load,
        ),
      ];
    }
    final stats = state.stats;
    return [
      if (failure != null && !state.failedOnLoadMore)
        ChildRecordsStaleBanner(onRetry: cubit.load),
      if (stats != null) ...[_StatsCard(stats: stats), AppSpacing.vGap16],
      if (state.records.isEmpty)
        ChildRecordsEmpty(
          message: l10n.parentP2AttendanceEmpty,
          icon: Icons.event_available_outlined,
        )
      else
        for (final record in state.records) ...[
          _RecordTile(record: record),
          AppSpacing.vGap8,
        ],
      if (failure != null && state.failedOnLoadMore)
        ChildRecordsError(
          message: childRecordsFailureText(l10n, failure),
          onRetry: cubit.loadMore,
        )
      else if (state.hasMore)
        Center(
          child: TextButton(
            onPressed: state.loadingMore ? null : cubit.loadMore,
            child: state.loadingMore
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.parentP2LoadMore),
          ),
        ),
      if (state.total > 0 && state.records.isNotEmpty)
        Center(
          child: Text(
            l10n.parentP2ShowingCount(state.records.length, state.total),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
    ];
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats});

  final ChildAttendanceStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final hasData = stats.totalSessions > 0;
    return ChildRecordsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.parentP2AttendanceRate,
            style: tt.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          AppSpacing.vGap8,
          Text(
            hasData ? '${stats.attendanceRate.round()}%' : l10n.parentP2NoData,
            style: (hasData ? tt.headlineMedium : tt.titleMedium)?.copyWith(
              fontWeight: FontWeight.w700,
              color: hasData ? cs.primary : cs.onSurfaceVariant,
            ),
          ),
          if (hasData) ...[
            AppSpacing.vGap8,
            ClipRRect(
              borderRadius: AppRadius.borderFull,
              child: LinearProgressIndicator(
                value: stats.attendanceRate / 100,
                minHeight: 8,
                backgroundColor: cs.surfaceContainerHighest,
              ),
            ),
          ],
          AppSpacing.vGap16,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _StatPill(
                label: l10n.parentP2AttendanceTotal,
                value: stats.totalSessions,
                tone: ChildRecordsTone.neutral,
              ),
              _StatPill(
                label: l10n.parentP2AttendancePresent,
                value: stats.presentCount,
                tone: ChildRecordsTone.success,
              ),
              _StatPill(
                label: l10n.parentP2AttendanceLate,
                value: stats.lateCount,
                tone: ChildRecordsTone.warning,
              ),
              _StatPill(
                label: l10n.parentP2AttendanceAbsent,
                value: stats.absentCount,
                tone: ChildRecordsTone.danger,
              ),
              _StatPill(
                label: l10n.parentP2AttendanceExcused,
                value: stats.excusedCount,
                tone: ChildRecordsTone.info,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final int value;
  final ChildRecordsTone tone;

  @override
  Widget build(BuildContext context) {
    final color = childRecordsToneColor(context, tone);
    final tt = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 88),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: AppRadius.borderMd,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$value',
            style: tt.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(label, style: tt.bodySmall?.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.record});

  final ChildAttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final date = record.date;
    final subtitle = [
      if (record.sessionNumber > 0)
        l10n.parentP2SessionNumber(record.sessionNumber),
      if (date != null) formatChildDay(date),
    ].join(' · ');
    final checkIn = record.checkInTime;
    return ChildRecordsCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                record.className ?? l10n.parentP2UnknownClass,
                style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              if (checkIn != null)
                Text(
                  l10n.parentP2AttendanceCheckIn(checkIn),
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
            ],
          ),
          _AttendanceStatusChip(record: record),
        ],
      ),
    );
  }
}

class _AttendanceStatusChip extends StatelessWidget {
  const _AttendanceStatusChip({required this.record});

  final ChildAttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, tone, icon) = switch (record.status) {
      ChildAttendanceStatus.present => (
        l10n.parentP2AttendancePresent,
        ChildRecordsTone.success,
        Icons.check_circle_outline,
      ),
      ChildAttendanceStatus.late => (
        record.lateMinutes > 0
            ? l10n.parentP2AttendanceLateMinutes(record.lateMinutes)
            : l10n.parentP2AttendanceLate,
        ChildRecordsTone.warning,
        Icons.schedule,
      ),
      ChildAttendanceStatus.absent => (
        l10n.parentP2AttendanceAbsent,
        ChildRecordsTone.danger,
        Icons.cancel_outlined,
      ),
      ChildAttendanceStatus.excused => (
        l10n.parentP2AttendanceExcused,
        ChildRecordsTone.info,
        Icons.assignment_turned_in_outlined,
      ),
      ChildAttendanceStatus.unknown => (
        l10n.parentP2AttendanceUnknown,
        ChildRecordsTone.neutral,
        Icons.help_outline,
      ),
    };
    return ChildRecordsChip(label: label, tone: tone, icon: icon);
  }
}
