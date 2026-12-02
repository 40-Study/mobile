import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/home/widgets/home_section.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Khối "Tuần này" (một con): số liệu inline + điểm theo lớp.
/// Không có số liệu thật → ẩn khối, không hiện placeholder.
class HomeWeekSection extends StatelessWidget {
  const HomeWeekSection({
    super.key,
    required this.analytics,
    required this.status,
    required this.onRetry,
    this.errorMessage,
    this.onViewInsights,
    this.attendance,
  });

  final ParentAnalyticsData? analytics;

  /// Chuyên cần tuần này từ điểm danh; null = chưa có buổi.
  final ParentWeekAttendance? attendance;
  final HomeSectionStatus status;
  final VoidCallback onRetry;
  final String? errorMessage;
  final VoidCallback? onViewInsights;

  static const _maxClassRows = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final List<Widget> rows;
    switch (status) {
      case HomeSectionStatus.initial:
      case HomeSectionStatus.loading:
        rows = const [HomeSkeletonRow()];
      case HomeSectionStatus.failure:
        rows = [
          HomeInlineError(
            message: errorMessage ?? l10n.parentHomeAnalyticsLoadFailed,
            onRetry: onRetry,
          ),
        ];
      case HomeSectionStatus.success:
        final data = analytics;
        final hasScores =
            data != null &&
            (data.averageScore != null || data.classGrades.isNotEmpty);
        if (!hasScores && attendance == null) return const SizedBox.shrink();
        rows = [
          _StatsLine(data: hasScores ? data : null, attendance: attendance),
          if (data != null)
            for (final g in data.classGrades.take(_maxClassRows))
              AppListRow(
                title: g.className.isEmpty
                    ? l10n.parentClassDefaultName
                    : g.className,
                trailing: Text(
                  '${_score(context, g.score)}/${_score(context, g.maxScore)}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
        ];
    }
    return HomeSection(
      title: l10n.parentHomeWeekTitle,
      actionLabel: l10n.parentHomeViewInsights,
      onAction: onViewInsights,
      children: rows,
    );
  }
}

// 1 chữ số thập phân, dấu theo locale (8,1 / 8.1)
String _score(BuildContext context, double v) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return (NumberFormat.decimalPattern(locale)
        ..minimumFractionDigits = 0
        ..maximumFractionDigits = 1)
      .format(v);
}

class _StatsLine extends StatelessWidget {
  const _StatsLine({required this.data, this.attendance});

  final ParentAnalyticsData? data;
  final ParentWeekAttendance? attendance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final data = this.data;
    final graded = data == null
        ? 0
        : data.gradedClassCount ?? data.classGrades.length;
    final average = data?.averageScore;
    final week = attendance;

    TextSpan stat(String value, String label) => TextSpan(
      children: [
        TextSpan(text: value, style: tt.titleMedium),
        TextSpan(text: ' $label'),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Wrap(
        spacing: AppSpacing.xl,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (week != null)
            Text.rich(
              stat(
                '${(week.attended * 100 / week.total).round()}%',
                l10n.parentAttendanceRateUnit,
              ),
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          if (average != null)
            Text.rich(
              stat(_score(context, average), l10n.parentHomeAvgScoreLabel),
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          if (graded > 0)
            Text.rich(
              stat('$graded', l10n.parentHomeGradedClassesLabel),
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          // Dữ liệu demo phải gắn nhãn
          if (data != null && data.isPreview)
            Text(
              l10n.parentDemoDataBadge,
              style: tt.labelMedium?.copyWith(color: cs.tertiary),
            ),
        ],
      ),
    );
  }
}
