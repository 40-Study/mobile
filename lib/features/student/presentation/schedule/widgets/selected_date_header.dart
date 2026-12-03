import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Tiêu đề mục "ca học của ngày chọn": thứ + ngày, nhãn Hôm nay, số hoạt động.
class SelectedDateHeader extends StatelessWidget {
  const SelectedDateHeader({
    super.key,
    required this.selectedDate,
    required this.itemCount,
  });

  final DateTime selectedDate;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final isToday = _isToday(selectedDate);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          // Wrap để nhãn "Hôm nay" xuống dòng khi chữ lớn
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                header: true,
                child: Text(
                  _formatFullDate(l10n, selectedDate),
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              if (isToday)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: AppRadius.borderFull,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    child: Text(
                      l10n.studentScheduleTodayBadge,
                      style: tt.labelSmall?.copyWith(
                        color: cs.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        AppSpacing.hGap8,
        Flexible(
          child: Text(
            l10n.studentScheduleActivityCount(itemCount),
            textAlign: TextAlign.end,
            style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      ],
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  String _formatFullDate(AppLocalizations l10n, DateTime date) {
    final weekdays = [
      l10n.studentWeekdayMonday,
      l10n.studentWeekdayTuesday,
      l10n.studentWeekdayWednesday,
      l10n.studentWeekdayThursday,
      l10n.studentWeekdayFriday,
      l10n.studentWeekdaySaturday,
      l10n.studentWeekdaySunday,
    ];
    final weekday = weekdays[date.weekday - 1];
    return '$weekday, ${date.day}/${date.month}/${date.year}';
  }
}
