import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/bloc/schedule/parent_timetable_cubit.dart';
import 'package:study/features/parent/bloc/schedule/parent_timetable_state.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_session_time.dart';
import 'package:study/features/parent/data/models/parent_timetable_entry.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Khối "Thời khoá biểu hằng tuần" (lịch lặp tuần, giống tab Lịch học web).
class ParentWeeklyTimetableSection extends StatelessWidget {
  const ParentWeeklyTimetableSection({super.key, required this.children});

  // Danh sách con để lấy tên + màu badge
  final List<FamilyScopeChild> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.parentP1TimetableTitle,
              style: tt.titleSmall?.copyWith(
                color: cs.slate900,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 8),
          BlocBuilder<ParentTimetableCubit, ParentTimetableState>(
            builder: (context, state) => switch (state.status) {
              ParentTimetableStatus.initial ||
              ParentTimetableStatus.loading => const _TimetableCard(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              ),
              ParentTimetableStatus.failure => _TimetableCard(
                child: _Message(
                  icon: Icons.sync_problem,
                  text: l10n.parentP1TimetableLoadFailed,
                  action: TextButton.icon(
                    onPressed: context.read<ParentTimetableCubit>().retry,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(l10n.parentP1TimetableRetry),
                  ),
                ),
              ),
              ParentTimetableStatus.success => _buildSuccess(context, state),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSuccess(BuildContext context, ParentTimetableState state) {
    final l10n = AppLocalizations.of(context)!;
    final showChildHeader = state.timetables.length > 1;
    final today = ParentSessionTime.vnToday();

    if (state.timetables.isEmpty) {
      return _TimetableCard(
        child: _Message(
          icon: Icons.event_note_outlined,
          text: l10n.parentP1TimetableEmpty,
        ),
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
          _TimetableCard(
            child: switch (tt.access) {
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
          ),
          const SizedBox(height: 10),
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
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: AppSpacing.paddingVerticalSm,
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: child.badgeColor,
            child: Text(
              child.initialLetter,
              style: tt.labelSmall?.copyWith(
                color: _darker(child.badgeColor),
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
          AppSpacing.hGap8,
          Expanded(
            child: Text(
              child.className != null
                  ? '${child.name} • ${child.className}'
                  : child.name,
              style: tt.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.slate800,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Chữ đậm tương phản trên nền badge pastel (như ParentScheduleCard)
Color _darker(Color bg) {
  final hsl = HSLColor.fromColor(bg);
  return hsl
      .withLightness((hsl.lightness - 0.45).clamp(0.15, 0.4))
      .withSaturation((hsl.saturation + 0.3).clamp(0.5, 1.0))
      .toColor();
}

class _LiveRow extends StatelessWidget {
  const _LiveRow({required this.live});

  final ParentTimetableLiveSession live;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final day = DateFormat.MMMEd(locale).format(live.date);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$day · ${live.startTime}–${live.endTime}',
            style: tt.bodySmall?.copyWith(
              color: cs.slate700,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            [
              live.className,
              ?live.topic,
            ].where((s) => s.isNotEmpty).join(' · '),
            style: tt.bodyMedium?.copyWith(
              color: cs.slate900,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimetableCard extends StatelessWidget {
  const _TimetableCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: child,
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
    final tt = Theme.of(context).textTheme;
    return Column(
      children: [
        Icon(icon, color: cs.slate400, size: 28),
        const SizedBox(height: 6),
        Text(
          text,
          style: tt.bodySmall?.copyWith(color: cs.slate500),
          textAlign: TextAlign.center,
        ),
        ?action,
      ],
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
    final locale = Localizations.localeOf(context).toLanguageTag();
    // 1/1/2024 là thứ Hai => cộng weekday-1 để lấy tên thứ theo locale
    final dayFormat = DateFormat.EEEE(locale);
    String dayName(int weekday) => dayFormat.format(DateTime(2024, 1, weekday));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          if (i == 0 || entries[i - 1].weekday != entries[i].weekday) ...[
            if (i > 0) const Divider(height: 16),
            Text(
              dayName(entries[i].weekday),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.blue600,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
          ],
          _EntryRow(entry: entries[i]),
        ],
        if (liveSessions.isNotEmpty) ...[
          if (entries.isNotEmpty) const Divider(height: 16),
          Text(
            l10n.parentP1TimetableLiveTitle,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.blue600,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          for (final live in liveSessions) _LiveRow(live: live),
        ],
      ],
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry});

  final ParentTimetableEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final dateFormat = DateFormat.yMd(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final today = ParentSessionTime.vnToday();
    final from = entry.effectiveFrom;
    final until = entry.effectiveUntil;
    final meta = [
      if (entry.room case final room?) l10n.parentP1TimetableRoom(room),
      ?entry.teacherName,
      if (from != null && from.isAfter(today))
        l10n.parentP1TimetableFrom(dateFormat.format(from)),
      if (until != null) l10n.parentP1TimetableUntil(dateFormat.format(until)),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              '${entry.startTime}–${entry.endTime}',
              style: tt.bodySmall?.copyWith(
                color: cs.slate700,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.className,
                  style: tt.bodyMedium?.copyWith(
                    color: cs.slate900,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (meta.isNotEmpty)
                  Text(
                    meta.join(' · '),
                    style: tt.bodySmall?.copyWith(color: cs.slate500),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
