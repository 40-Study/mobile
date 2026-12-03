import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_state.dart';
import 'package:study/features/parent/bloc/schedule/parent_timetable_cubit.dart';
import 'package:study/features/parent/bloc/schedule/parent_timetable_state.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_session_time.dart';
import 'package:study/features/parent/data/models/parent_timetable_entry.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_room_label.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekday_names.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/repository/parent_schedule_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Con cần tải thời khoá biểu; bỏ con mẫu (dev) vì không có API thật.
@visibleForTesting
List<String> timetableChildIds(ParentScheduleState state) {
  const sampleIds = {
    ParentScheduleRepositoryImpl.studentMinhId,
    ParentScheduleRepositoryImpl.studentLanId,
  };
  // List mẫu (dev) có cả Tùng => loại luôn, chỉ dùng TKB của con thật
  final isSampleList = state.children.any((c) => sampleIds.contains(c.id));
  final excluded = {
    ...sampleIds,
    if (isSampleList) ParentScheduleRepositoryImpl.studentTungId,
  };
  final ids = state.selectedChildId != null
      ? [state.selectedChildId!]
      : state.children.map((c) => c.id).toList();
  return ids.where((id) => !excluded.contains(id)).toList();
}

/// "Thời khoá biểu hằng tuần": mỗi lớp một dòng phẳng `T2, T4 · 19:00–20:30`.
class ParentWeeklyTimetableSection extends StatelessWidget {
  const ParentWeeklyTimetableSection({super.key, required this.children});

  // Danh sách con để lấy tên khi xem nhiều con
  final List<FamilyScopeChild> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ParentSectionHeader(l10n.parentP1TimetableTitle),
        BlocBuilder<ParentTimetableCubit, ParentTimetableState>(
          builder: (context, state) => switch (state.status) {
            ParentTimetableStatus.initial ||
            ParentTimetableStatus.loading => const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
            ),
            ParentTimetableStatus.failure => _Message(
              icon: Icons.sync_problem,
              text: l10n.parentP1TimetableLoadFailed,
              action: TextButton(
                onPressed: context.read<ParentTimetableCubit>().retry,
                child: Text(l10n.parentP1TimetableRetry),
              ),
            ),
            ParentTimetableStatus.success => _buildSuccess(context, state),
          },
        ),
      ],
    );
  }

  Widget _buildSuccess(BuildContext context, ParentTimetableState state) {
    final l10n = AppLocalizations.of(context)!;
    final showChildHeader = state.timetables.length > 1;
    final today = ParentSessionTime.vnToday();

    if (state.timetables.isEmpty) {
      return _Message(
        icon: Icons.event_note_outlined,
        text: l10n.parentP1TimetableEmpty,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final tt in state.timetables) ...[
          if (showChildHeader)
            if (children.where((c) => c.id == tt.childId).firstOrNull
                case final child?)
              _ChildHeader(child: child),
          switch (tt.access) {
            ParentTimetableAccess.permissionDenied => _Message(
              icon: Icons.lock_outline_rounded,
              text: l10n.parentP1TimetableDenied,
            ),
            ParentTimetableAccess.notLinked => _Message(
              icon: Icons.link_off_rounded,
              text: l10n.parentP1TimetableNotLinked,
            ),
            ParentTimetableAccess.allowed => _EntryList(
              entries: tt.entries.where((e) => e.isActiveOn(today)).toList(),
              liveSessions: tt.liveSessions
                  .where((l) => l.isUpcomingOn(today))
                  .toList(),
            ),
          },
        ],
      ],
    );
  }
}

class _ChildHeader extends StatelessWidget {
  const _ChildHeader({required this.child});

  final FamilyScopeChild child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: Text(
        child.className != null
            ? '${child.name} · ${child.className}'
            : child.name,
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: cs.onSurfaceVariant),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(icon, color: cs.onSurfaceVariant, size: 20),
          AppSpacing.hGap8,
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

class _EntryList extends StatelessWidget {
  const _EntryList({required this.entries, this.liveSessions = const []});

  final List<ParentTimetableEntry> entries;
  final List<ParentTimetableLiveSession> liveSessions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (entries.isEmpty && liveSessions.isEmpty) {
      return _Message(
        icon: Icons.event_note_outlined,
        text: l10n.parentP1TimetableEmpty,
      );
    }
    // Gộp lịch theo lớp, giữ thứ tự xuất hiện
    final byClass = <String, List<ParentTimetableEntry>>{};
    for (final e in entries) {
      byClass.putIfAbsent(e.className, () => []).add(e);
    }
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dayFormat = DateFormat('dd/MM', locale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppRowGroup(
          surface: false,
          children: [
            for (final e in byClass.entries)
              _ClassRow(className: e.key, entries: e.value),
          ],
        ),
        if (liveSessions.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: Text(
              l10n.parentP1TimetableLiveTitle,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          AppRowGroup(
            surface: false,
            children: [
              for (final live in liveSessions)
                AppListRow(
                  title: [
                    live.className,
                    ?live.topic,
                  ].where((s) => s.isNotEmpty).join(' · '),
                  subtitle:
                      '${parentWeekdayShort(l10n, live.date.weekday)} '
                      '${dayFormat.format(live.date)} · '
                      '${live.startTime}–${live.endTime}',
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Một lớp: các buổi cùng giờ gộp thành `T2, T4 · 19:00–20:30`.
class _ClassRow extends StatelessWidget {
  const _ClassRow({required this.className, required this.entries});

  final String className;
  final List<ParentTimetableEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final today = ParentSessionTime.vnToday();
    // dd/MM/yyyy cho khớp các ngày khác trong app
    final dateFormat = DateFormat('dd/MM/yyyy');
    final slots = <String, List<int>>{};
    final sorted = [...entries]..sort((a, b) => a.weekday - b.weekday);
    for (final e in sorted) {
      slots.putIfAbsent('${e.startTime}–${e.endTime}', () => []).add(e.weekday);
    }
    final first = entries.first;
    final from = first.effectiveFrom;
    final until = first.effectiveUntil;
    final meta = [
      ?parentRoomLabel(l10n, first.room),
      ?first.teacherName,
      if (from != null && from.isAfter(today))
        l10n.parentP1TimetableFrom(dateFormat.format(from)),
      if (until != null) l10n.parentP1TimetableUntil(dateFormat.format(until)),
    ];
    return AppListRow(
      title: className,
      subtitle: [
        for (final s in slots.entries)
          [
            s.value.map((d) => parentWeekdayShort(l10n, d)).join(', '),
            s.key,
          ].join(' · '),
        if (meta.isNotEmpty) meta.join(' · '),
      ].join('\n'),
    );
  }
}
