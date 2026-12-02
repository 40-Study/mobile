import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/l10n/app_localizations.dart';

/// Thẻ tổng quan (thẻ nổi duy nhất của Trang chủ): chuyên cần %, điểm TB,
/// số bài quá hạn. Thiếu nguồn → "—".
class HomeOverviewCard extends StatelessWidget {
  const HomeOverviewCard({
    super.key,
    this.attendanceRate,
    this.averageScore,
    this.overdueCount,
    this.overduePartial = false,
    this.onTap,
  });

  /// 0–100.
  final double? attendanceRate;
  final double? averageScore;
  final int? overdueCount;

  /// Danh sách quá hạn chưa tải đủ → hiện "n+".
  final bool overduePartial;
  final VoidCallback? onTap;

  static const _dash = '—';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final rate = attendanceRate;
    final avg = averageScore;
    final overdue = overdueCount;
    final scoreFormat = NumberFormat.decimalPattern(locale)
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = 1;

    final divider = VerticalDivider(
      width: 1,
      thickness: 1,
      color: cs.outlineVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Material(
        color: cs.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: cs.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('home_overview_card'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _Stat(
                    value: rate == null ? _dash : '${rate.round()}%',
                    label: l10n.parentInsightsAttendanceRate,
                  ),
                  divider,
                  _Stat(
                    value: avg == null ? _dash : scoreFormat.format(avg),
                    label: l10n.parentInsightsAverageScore,
                  ),
                  divider,
                  _Stat(
                    value: overdue == null
                        ? _dash
                        : '$overdue${overduePartial ? '+' : ''}',
                    label: l10n.parentInsightsOverdue,
                    // Đỏ chỉ khi có bài quá hạn
                    color: (overdue ?? 0) > 0 ? cs.error : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.color});

  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: tt.headlineSmall?.copyWith(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                height: 1.1,
                color: color ?? cs.onSurface,
              ),
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: tt.labelSmall?.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
