import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/data/streak/learning_streak.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Phần chuỗi ngày học trong sheet chuỗi: số ngày liên tiếp, dải 7 ngày,
/// lời nhắc theo reminder_stage và nút "Học ngay".
class LearningStreakSection extends StatelessWidget {
  const LearningStreakSection({
    super.key,
    required this.streak,
    this.onStudyNow,
  });

  final LearningStreak streak;

  /// null = nơi mở sheet không có chỗ để học tiếp (vd từ thông báo) → ẩn nút.
  final VoidCallback? onStudyNow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final nudge = _nudge(context);
    final activities = learningActivitiesText(l10n, streak.activities);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: l10n.studentLearningStreakSemantics(
            streak.current,
            streak.longest,
          ),
          excludeSemantics: true,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: AppSpacing.sm,
            children: [
              Text(
                '${streak.current}',
                style: tt.displaySmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              Text(
                l10n.studentLearningStreakDaysInRow,
                style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                l10n.studentLearningStreakLongest(streak.longest),
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
        AppSpacing.vGap12,
        _WeekStrip(days: streak.last7Days),
        if (nudge != null) ...[AppSpacing.vGap12, nudge],
        if (activities != null)
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              key: const Key('learning_streak_what_counts'),
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
              expandedAlignment: Alignment.centerLeft,
              title: Text(
                l10n.studentLearningStreakWhatCounts,
                style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              children: [
                Text(
                  activities,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          )
        else
          AppSpacing.vGap12,
        if (!streak.activeToday && onStudyNow != null) ...[
          AppButton(
            key: const Key('learning_streak_study_now'),
            label: l10n.studentLearningStreakStudyNow,
            icon: Icons.play_arrow_rounded,
            onPressed: onStudyNow,
          ),
          AppSpacing.vGap16,
        ],
      ],
    );
  }

  // Sắp đứt ưu tiên trước; nghỉ 1–2 ngày nhắc nhẹ, từ 3 ngày nhắc mạnh hơn
  Widget? _nudge(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final cs = Theme.of(context).colorScheme;
    if (streak.activeToday) return null;
    final days = streak.inactiveDays ?? 0;
    if (streak.atRisk) {
      return _Note(
        icon: Icons.local_fire_department_rounded,
        color: tokens.streak,
        background: tokens.streakContainer,
        title: l10n.studentLearningStreakAtRiskTitle,
        text: l10n.studentLearningStreakAtRiskBody(streak.current),
      );
    }
    return switch (streak.reminderStage) {
      LearningReminderStage.strong => _Note(
        icon: Icons.info_outline_rounded,
        color: cs.onSurfaceVariant,
        background: cs.surfaceContainerHighest,
        title: l10n.studentLearningStreakStrongTitle,
        text: l10n.studentLearningStreakStrongBody(days),
      ),
      LearningReminderStage.gentle => Text(
        l10n.studentLearningStreakGentle(days),
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
      ),
      LearningReminderStage.none => null,
    };
  }
}

/// Câu giải thích "một ngày học" từ nhãn activities của backend; nhãn lạ bỏ
/// qua, không còn nhãn nào thì null.
String? learningActivitiesText(AppLocalizations l10n, List<String> labels) {
  final parts = <String>[
    for (final label in labels)
      ?switch (label) {
        'lesson_progress' => l10n.studentLearningStreakActivityLesson,
        'learning_session' => l10n.studentLearningStreakActivitySession,
        'submission' => l10n.studentLearningStreakActivitySubmission,
        'live_session_join' => l10n.studentLearningStreakActivityLive,
        'class_attendance' => l10n.studentLearningStreakActivityAttendance,
        _ => null,
      },
  ];
  if (parts.isEmpty) return null;
  return l10n.studentLearningStreakWhatCountsBody(parts.join(', '));
}

class _Note extends StatelessWidget {
  const _Note({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: AppSpacing.paddingMd,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: AppSpacing.lg + AppSpacing.xs),
            AppSpacing.hGap12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    text,
                    style: tt.bodySmall?.copyWith(color: cs.onSurface),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dải 7 ngày (cũ → hôm nay); ô hôm nay viền đứt khi chưa học.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.days});

  final List<LearningDay> days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final format = DateFormat(
      l10n.studentLearningStreakWeekdayPattern,
      l10n.localeName,
    );
    return Row(
      children: [
        for (var i = 0; i < days.length; i++)
          Expanded(
            child: Builder(
              builder: (context) {
                final day = days[i];
                final isToday = i == days.length - 1;
                final label = isToday
                    ? l10n.studentLearningStreakToday
                    : format.format(day.date);
                const size = 30.0;
                final Widget dot;
                if (day.active) {
                  dot = Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: tokens.streak,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: AppSpacing.md + AppSpacing.xs,
                      color: cs.surface,
                    ),
                  );
                } else if (isToday) {
                  dot = CustomPaint(
                    key: const Key('learning_streak_today_pending'),
                    size: const Size.square(size),
                    painter: _DashedRing(tokens.streak),
                  );
                } else {
                  dot = Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      shape: BoxShape.circle,
                    ),
                  );
                }
                return Semantics(
                  label: day.active
                      ? l10n.studentLearningStreakDayActive(label)
                      : l10n.studentLearningStreakDayInactive(label),
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      dot,
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontWeight: isToday
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _DashedRing extends CustomPainter {
  const _DashedRing(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const segments = 12;
    const sweep = 2 * math.pi / segments;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final rect = Offset.zero & size;
    final arc = rect.deflate(1);
    for (var i = 0; i < segments; i++) {
      canvas.drawArc(arc, i * sweep, sweep * 0.6, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedRing oldDelegate) => oldDelegate.color != color;
}

/// Dòng "Chuỗi N ngày sắp đứt" ở Trang chủ, chỉ hiện khi at_risk.
class LearningStreakAtRiskRow extends StatelessWidget {
  const LearningStreakAtRiskRow({
    super.key,
    required this.streak,
    required this.onTap,
  });

  final LearningStreak streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    return AppListRow(
      key: const Key('learning_streak_at_risk_row'),
      padding: AppSpacing.paddingVerticalMd,
      onTap: onTap,
      leading: AppIconBadge(
        Icons.local_fire_department_rounded,
        color: tokens.streak,
        background: tokens.streakContainer,
      ),
      title: l10n.studentLearningStreakHomeAtRiskTitle(streak.current),
      subtitle: l10n.studentLearningStreakHomeAtRiskSubtitle,
    );
  }
}
