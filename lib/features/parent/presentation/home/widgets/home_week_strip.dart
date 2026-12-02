import 'package:flutter/material.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekday_names.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Trạng thái một ngày trong dải "Tuần này".
enum HomeWeekDayState { present, late, absent, excused, upcoming, none }

/// Một ô ngày của dải tuần.
typedef HomeWeekDay = ({DateTime date, HomeWeekDayState state});

/// Dữ liệu dải tuần: 7 ngày T2..CN + số buổi đã học / tổng tuần.
class HomeWeekSummary {
  const HomeWeekSummary({
    required this.days,
    required this.done,
    required this.total,
  });

  /// Gộp điểm danh (ngày đã qua) + lịch sắp học trong tuần (thứ Hai đầu tuần).
  factory HomeWeekSummary.from({
    required DateTime now,
    required List<ChildAttendanceRecord> records,
    required List<ParentScheduleItem> sessions,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final nextMonday = monday.add(const Duration(days: 7));
    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    final weekRecords = [
      for (final r in records)
        if (r.date != null &&
            !r.date!.isBefore(monday) &&
            r.date!.isBefore(nextMonday) &&
            r.status != ChildAttendanceStatus.unknown)
          r,
    ];
    // Buổi đã có điểm danh (cùng lớp + ngày) → không đếm lại là sắp học
    final upcoming = [
      for (final s in sessions)
        if (s.startAt?.toLocal() case final start?
            when !start.isBefore(monday) &&
                start.isBefore(nextMonday) &&
                s.statusAt(now) != ParentSessionStatus.completed &&
                !weekRecords.any(
                  (r) =>
                      sameDay(r.date!, start) &&
                      (r.classId == null || r.classId == s.classId),
                ))
          start,
    ];

    final days = <HomeWeekDay>[];
    for (var i = 0; i < 7; i++) {
      final day = monday.add(Duration(days: i));
      final statuses = {
        for (final r in weekRecords)
          if (sameDay(r.date!, day)) r.status,
      };
      final state = statuses.contains(ChildAttendanceStatus.absent)
          ? HomeWeekDayState.absent
          : statuses.contains(ChildAttendanceStatus.late)
          ? HomeWeekDayState.late
          : statuses.contains(ChildAttendanceStatus.present)
          ? HomeWeekDayState.present
          : statuses.contains(ChildAttendanceStatus.excused)
          ? HomeWeekDayState.excused
          : upcoming.any((u) => sameDay(u, day))
          ? HomeWeekDayState.upcoming
          : HomeWeekDayState.none;
      days.add((date: day, state: state));
    }
    return HomeWeekSummary(
      days: days,
      done: weekRecords.length,
      total: weekRecords.length + upcoming.length,
    );
  }

  final List<HomeWeekDay> days;

  /// Buổi đã điểm danh trong tuần.
  final int done;

  /// Đã điểm danh + còn sắp học trong tuần.
  final int total;
}

/// Mục "Tuần này" (.wk2): tiêu đề + link "x/y buổi" + 7 ô ngày cao 28.
class HomeWeekSection extends StatelessWidget {
  const HomeWeekSection({
    super.key,
    required this.summary,
    required this.now,
    this.onOpen,
  });

  final HomeWeekSummary summary;
  final DateTime now;

  /// Mở Chuyên cần.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasSessions = summary.total > 0;
    return Column(
      key: const Key('home_week_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ParentSectionHeader(
          l10n.parentHomeThisWeek,
          actionLabel: hasSessions
              ? l10n.parentHomeWeekSessions(summary.done, summary.total)
              : null,
          onAction: hasSessions ? onOpen : null,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            kParentSectionHPadding,
            2,
            kParentSectionHPadding,
            4,
          ),
          child: Row(
            children: [
              for (final (i, d) in summary.days.indexed) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: _DayCell(day: d, isToday: _sameDay(d.date, now)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.isToday});

  final HomeWeekDay day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final state = day.state;
    final fill = switch (state) {
      HomeWeekDayState.present => tokens.success,
      HomeWeekDayState.late || HomeWeekDayState.absent => tokens.warning,
      // Có phép = primary (quy tắc màu phụ huynh)
      HomeWeekDayState.excused => cs.primary,
      HomeWeekDayState.upcoming => Colors.transparent,
      HomeWeekDayState.none => cs.surfaceContainer,
    };
    final status = switch (state) {
      HomeWeekDayState.present => l10n.parentP2AttendancePresent,
      HomeWeekDayState.late => l10n.parentP2AttendanceLate,
      HomeWeekDayState.absent => l10n.parentP2AttendanceAbsent,
      HomeWeekDayState.excused => l10n.parentP2AttendanceExcused,
      HomeWeekDayState.upcoming => l10n.parentHomeWeekUpcoming,
      HomeWeekDayState.none => l10n.parentHomeWeekNoSession,
    };
    final label = [
      parentWeekdayName(l10n, day.date.weekday),
      if (isToday) l10n.parentHomeTodayTitle,
      status,
    ].join(', ');
    Widget box = Container(
      height: 28,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(8),
      ),
    );
    if (state == HomeWeekDayState.upcoming) {
      box = CustomPaint(
        foregroundPainter: _DashedRRectPainter(color: cs.primary),
        child: box,
      );
    }
    return Semantics(
      key: Key('home_week_day_${day.date.weekday}'),
      label: label,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          box,
          const SizedBox(height: 4),
          Text(
            parentWeekdayShort(l10n, day.date.weekday),
            textAlign: TextAlign.center,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.visible,
            style: tt.labelSmall?.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: isToday ? cs.primary : cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Viền đứt 2dp bo 8 cho ô "sắp học".
class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({required this.color});

  final Color color;

  static const _stroke = 2.0;
  static const _dash = 4.0;
  static const _gap = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke;
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(_stroke / 2),
      const Radius.circular(8 - _stroke / 2),
    );
    final path = Path()..addRRect(rrect);
    final dashed = Path();
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        dashed.addPath(metric.extractPath(d, d + _dash), Offset.zero);
        d += _dash + _gap;
      }
    }
    canvas.drawPath(dashed, paint);
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) => old.color != color;
}
