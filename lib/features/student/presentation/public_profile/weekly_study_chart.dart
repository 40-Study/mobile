import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Ngày "hôm nay" theo giờ Việt Nam (UTC+7), khớp cách backend gom
/// `weekly_study_minutes`.
DateTime vietnamToday([DateTime? now]) {
  final vn = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 7));
  return DateTime.utc(vn.year, vn.month, vn.day);
}

String _weekday(AppLocalizations l10n, int weekday) => switch (weekday) {
  DateTime.monday => l10n.studentAchievementWeekdayMon,
  DateTime.tuesday => l10n.studentAchievementWeekdayTue,
  DateTime.wednesday => l10n.studentAchievementWeekdayWed,
  DateTime.thursday => l10n.studentAchievementWeekdayThu,
  DateTime.friday => l10n.studentAchievementWeekdayFri,
  DateTime.saturday => l10n.studentAchievementWeekdaySat,
  _ => l10n.studentAchievementWeekdaySun,
};

/// Nhãn thứ cho [count] ngày gần nhất, phần tử cuối là hôm nay (giờ VN).
List<String> recentWeekdayLabels(
  AppLocalizations l10n, {
  int count = 7,
  DateTime? now,
}) {
  final today = vietnamToday(now);
  return [
    for (var i = count - 1; i >= 0; i--)
      _weekday(l10n, today.subtract(Duration(days: i)).weekday),
  ];
}

/// Biểu đồ cột nhỏ "Phút học 7 ngày" của hồ sơ công khai (một chuỗi, một
/// màu `primary`; giá trị từng ngày qua tooltip + semantics).
class WeeklyStudyMinutesChart extends StatelessWidget {
  const WeeklyStudyMinutesChart({super.key, required this.minutes, this.now});

  /// 7 số phút, phần tử cuối là hôm nay.
  final List<int> minutes;

  /// Chỉ để test cố định ngày.
  final DateTime? now;

  static const double _plotHeight = 72;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;
    final labels = recentWeekdayLabels(l10n, count: minutes.length, now: now);
    final maxValue = minutes.fold<int>(0, math.max);
    final total = minutes.fold<int>(0, (sum, value) => sum + value);
    return Column(
      key: const ValueKey('public_profile_weekly_minutes'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                l10n.studentPublicProfileWeeklyMinutes.toUpperCase(),
                style: tt.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              l10n.studentPublicProfileWeeklyMinutesTotal(total),
              style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < minutes.length; i++)
              Expanded(
                child: _Bar(
                  value: minutes[i],
                  ratio: maxValue == 0 ? 0 : minutes[i] / maxValue,
                  label: i == minutes.length - 1
                      ? l10n.studentPublicProfileToday
                      : labels[i],
                  shortLabel: labels[i],
                  isToday: i == minutes.length - 1,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.value,
    required this.ratio,
    required this.label,
    required this.shortLabel,
    required this.isToday,
  });

  final int value;
  final double ratio;
  final String label;
  final String shortLabel;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final description = l10n.studentPublicProfileWeeklyMinutesBar(label, value);
    // Ngày 0 phút vẫn có vạch nền mảnh để đọc được là "0", không phải thiếu.
    final height = value == 0
        ? 2.0
        : math.max(4.0, WeeklyStudyMinutesChart._plotHeight * ratio);
    return Tooltip(
      message: description,
      triggerMode: TooltipTriggerMode.tap,
      child: Semantics(
        container: true,
        label: description,
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: WeeklyStudyMinutesChart._plotHeight,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: height,
                    decoration: BoxDecoration(
                      color: value == 0 ? cs.outlineVariant : cs.primary,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppRadius.xs),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                shortLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tt.labelSmall?.copyWith(
                  color: isToday ? cs.onSurface : cs.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w700 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
