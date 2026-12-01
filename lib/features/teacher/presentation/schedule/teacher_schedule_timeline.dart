import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

import '../../data/teacher_core.dart';
import '../../data/teacher_session_phase.dart';
import '../widgets/teacher_attendance_strip.dart';
import '../widgets/teacher_expandable_calendar.dart';
import 'teacher_session_row.dart';

DateTime? teacherScheduleTime(TeacherOccurrence session, String time) {
  final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(time);
  if (match == null) return null;
  final hour = int.parse(match[1]!);
  final minute = int.parse(match[2]!);
  if (hour > 23 || minute > 59) return null;
  return DateTime(
    session.date.year,
    session.date.month,
    session.date.day,
    hour,
    minute,
  );
}

String _durationLabel(int minutes) {
  final hours = minutes ~/ 60;
  final remainder = minutes % 60;
  if (hours == 0) return '$minutes phút';
  if (remainder == 0) return '$hours giờ';
  return '$hours giờ $remainder phút';
}

class TeacherScheduleTimeline extends StatelessWidget {
  const TeacherScheduleTimeline({
    super.key,
    required this.rows,
    required this.daySessions,
    required this.dotFor,
    required this.buildCard,
  });

  final List<TeacherOccurrence> rows;
  final List<TeacherOccurrence> daySessions;
  final TeacherCalendarDot Function(TeacherOccurrence) dotFor;
  final Widget Function(TeacherOccurrence session) buildCard;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lineColor = cs.surfaceContainerHighest;
    final visible = rows.toSet();
    final hidden = daySessions
        .where((session) => !visible.contains(session))
        .toList();
    DateTime? latestEnd;
    final children = <Widget>[];

    for (var index = 0; index < rows.length; index++) {
      final session = rows[index];
      final start = teacherScheduleTime(session, session.start);
      final end = teacherScheduleTime(session, session.end);
      final previousEnd = latestEnd;
      if (start != null && previousEnd != null) {
        final gap = start.difference(previousEnd).inMinutes;
        if (gap >= 30 &&
            !hidden.any((row) {
              final hiddenStart = teacherScheduleTime(row, row.start);
              final hiddenEnd = teacherScheduleTime(row, row.end);
              return hiddenStart != null &&
                  hiddenEnd != null &&
                  hiddenStart.isBefore(start) &&
                  hiddenEnd.isAfter(previousEnd);
            })) {
          children.add(
            Stack(
              children: [
                Positioned(
                  left: 47.25,
                  top: 0,
                  bottom: 0,
                  width: 1.5,
                  child: ColoredBox(color: lineColor),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(56, 2, 0, 8),
                  child: Text(
                    'Nghỉ ${_durationLabel(gap)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          );
        }
      }
      if (end != null && (previousEnd == null || end.isAfter(previousEnd))) {
        latestEnd = end;
      }

      final dot = dotFor(session);
      final hollow = dot == TeacherCalendarDot.upcoming;
      children.add(
        Stack(
          children: [
            if (rows.length > 1)
              Positioned(
                left: 47.25,
                width: 1.5,
                top: index == 0 ? 20 : 0,
                bottom: index == rows.length - 1 ? null : 0,
                height: index == rows.length - 1 ? 20 : null,
                child: ColoredBox(color: lineColor),
              ),
            Positioned(
              left: 44,
              top: 16,
              child: Container(
                height: 8,
                width: 8,
                decoration: BoxDecoration(
                  color: hollow ? cs.surface : dot.color(cs),
                  border: hollow
                      ? Border.all(color: dot.color(cs), width: 1.5)
                      : null,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 44,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 9, right: 3),
                      child: Column(
                        children: [
                          _TimeLabel(session.start, bold: true),
                          _TimeLabel(session.end),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: buildCard(session)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _TimeLabel extends StatelessWidget {
  const _TimeLabel(this.value, {this.bold = false});

  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        value.isEmpty ? '—' : value,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: bold ? null : Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: bold ? FontWeight.w700 : null,
        ),
      ),
    ),
  );
}

class TeacherTimelineCard extends StatelessWidget {
  const TeacherTimelineCard({
    super.key,
    required this.session,
    required this.now,
    required this.dot,
    required this.onDetails,
    required this.onPreview,
    this.onAttendance,
    this.onJoin,
    this.heroLabel,
    this.attendance,
    this.attendanceFailed = false,
  });

  final TeacherAttendanceCounts? attendance;
  final bool attendanceFailed;

  final TeacherOccurrence session;
  final DateTime now;
  final TeacherCalendarDot dot;
  final String? heroLabel;
  final VoidCallback onDetails;
  final VoidCallback onPreview;
  final VoidCallback? onAttendance;
  final VoidCallback? onJoin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hero = heroLabel != null;
    final phase = session.phase(now);
    final topic = session.topic.trim();
    final shape = RoundedRectangleBorder(
      borderRadius: AppRadius.borderLg,
      side: BorderSide(
        color: _border(theme.colorScheme, phase),
        width: phase == TeacherSessionPhase.live ? 1.5 : 1,
      ),
    );
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: hero
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onDetails,
        onLongPress: onPreview,
        child: Padding(
          padding: EdgeInsets.all(hero ? 16 : 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hero) ...[
                TeacherSessionStatusLabel(
                  label: heroLabel!,
                  status: phase.name,
                ),
                AppSpacing.vGap8,
                Text(
                  '${session.start} – ${session.end}',
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                AppSpacing.vGap4,
              ],
              _className(theme),
              if (topic.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  topic,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: hero ? theme.colorScheme.onPrimaryContainer : null,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  if (!hero || session.projected)
                    TeacherSessionStatusLabel.phase(phase),
                  if (phase.started)
                    if (attendance case final counts?)
                      if (!counts.complete)
                        TeacherSessionStatusLabel(
                          label: counts.marked == 0
                              ? 'Chưa điểm danh'
                              : 'Còn ${counts.missing} chưa điểm danh',
                          status: 'unmarked',
                        )
                      else
                        const SizedBox.shrink()
                    else if (attendanceFailed)
                      const TeacherSessionStatusLabel(
                        label: 'Chưa kiểm tra được điểm danh',
                        status: 'unknown',
                      ),
                  if (session.json['hour_confirmation_status'] == 'needs_info')
                    const TeacherSessionStatusLabel(
                      label: 'Cần bổ sung',
                      status: 'needs_info',
                    ),
                ],
              ),
              if (phase.started)
                if (attendance case final counts?
                    when counts.total > 0 && (hero || !counts.complete)) ...[
                  AppSpacing.vGap12,
                  TeacherAttendanceStrip(
                    counts: counts,
                    foreground: hero
                        ? theme.colorScheme.onPrimaryContainer
                        : null,
                  ),
                ],
              if (hero || onAttendance != null) ...[
                const SizedBox(height: 8),
                _actions(theme),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Viền theo DONE-02; "outline" quá mờ nên buổi xa dùng onSurfaceVariant
  Color _border(ColorScheme cs, TeacherSessionPhase phase) => switch (phase) {
    TeacherSessionPhase.soon || TeacherSessionPhase.live => cs.primary,
    TeacherSessionPhase.done when attendance?.complete ?? false => cs.secondary,
    TeacherSessionPhase.done when attendance != null => cs.tertiary,
    _ => cs.onSurfaceVariant.withValues(alpha: 0.4),
  };

  Widget _actions(ThemeData theme) {
    final secondary = TextButton.styleFrom(
      foregroundColor: heroLabel != null
          ? theme.colorScheme.onPrimaryContainer
          : theme.colorScheme.primary,
      minimumSize: const Size(48, 48),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onAttendance != null)
          heroLabel != null
              ? FilledButton.icon(
                  onPressed: onAttendance,
                  icon: const Icon(Icons.fact_check_outlined),
                  label: const Text('Điểm danh ngay'),
                )
              : FilledButton.tonal(
                  onPressed: onAttendance,
                  child: const Text('Điểm danh ngay'),
                ),
        if (heroLabel != null)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              if (onJoin != null)
                TextButton.icon(
                  onPressed: onJoin,
                  style: secondary,
                  icon: const Icon(Icons.videocam_outlined),
                  label: const Text('Vào phòng'),
                ),
              TextButton(
                onPressed: onDetails,
                style: secondary,
                child: const Text('Chi tiết'),
              ),
            ],
          ),
      ],
    );
  }

  Widget _className(ThemeData theme) => Text(
    session.classData.name,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: theme.textTheme.titleMedium?.copyWith(
      color: heroLabel != null ? theme.colorScheme.onPrimaryContainer : null,
      fontWeight: FontWeight.w700,
    ),
  );
}
