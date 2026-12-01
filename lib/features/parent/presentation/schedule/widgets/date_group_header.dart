import 'package:flutter/material.dart';

import 'package:study/features/parent/presentation/schedule/widgets/parent_weekday_names.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Tiêu đề phân nhóm ngày cho danh sách ca học
/// (vd: • HÔM NAY, 21 THÁNG 9, 2026).
class DateGroupHeader extends StatelessWidget {
  const DateGroupHeader({
    super.key,
    required this.date,
    required this.sessionCount,
  });

  final DateTime date;
  final int sessionCount;

  String _formatHeaderTitle(AppLocalizations l10n) {
    final now = DateTime.now();
    final isToday = _isSameDay(date, now);
    final tomorrow = now.add(const Duration(days: 1));
    final isTomorrow = _isSameDay(date, tomorrow);

    final String dayPrefix;
    if (isToday) {
      dayPrefix = l10n.parentScheduleToday;
    } else if (isTomorrow) {
      dayPrefix = l10n.parentScheduleTomorrow;
    } else {
      dayPrefix = parentWeekdayName(l10n, date.weekday).toUpperCase();
    }

    return l10n.parentScheduleDateGroupTitle(
      dayPrefix,
      date.day,
      date.month,
      date.year,
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: AppSpacing.paddingVerticalSm,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Tiêu đề ngày in hoa
          Expanded(
            child: Text(
              _formatHeaderTitle(l10n),
              style: tt.labelMedium?.copyWith(
                color: cs.slate700,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          // Số ca học trong ngày
          Text(
            l10n.parentScheduleSessionCount(sessionCount),
            style: tt.labelMedium?.copyWith(color: cs.slate500),
          ),
        ],
      ),
    );
  }
}
