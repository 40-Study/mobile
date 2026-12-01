import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/data/models/parent_child_api_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Insight thật từ `GET /insights`: chỉ số, chuỗi theo mốc và ghi chú luật.
class RealInsightsView extends StatelessWidget {
  const RealInsightsView({
    super.key,
    required this.insights,
    required this.period,
    required this.onPeriodChanged,
  });

  final ParentChildInsightsModel insights;
  final String period;
  final ValueChanged<String> onPeriodChanged;

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final dayFormat = DateFormat('dd/MM');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final (key, label) in [
              ('week', l10n.parentInsightsPeriodWeek),
              ('month', l10n.parentInsightsPeriodMonth),
            ])
              ChoiceChip(
                label: Text(label),
                selected: period == key,
                onSelected: (_) => onPeriodChanged(key),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                label: l10n.parentInsightsAverageScore,
                metric: insights.averageScore,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricTile(
                label: l10n.parentInsightsAttendanceRate,
                metric: insights.attendanceRate,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _CountTile(
                label: l10n.parentInsightsSubmitted,
                value: insights.submittedCount,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _CountTile(
                label: l10n.parentInsightsOverdue,
                value: insights.overdueCount,
                isWarning: insights.overdueCount > 0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _SectionTitle(l10n.parentInsightsNotesTitle),
        const SizedBox(height: 8),
        if (insights.notes.isEmpty)
          Text(
            l10n.parentInsightsNoNotes,
            style: textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF64748B),
            ),
          )
        else
          for (final note in insights.notes)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: Color(0xFFD97706),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      note,
                      style: textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF334155),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        if (insights.series.isNotEmpty) ...[
          const SizedBox(height: 24),
          _SectionTitle(l10n.parentInsightsSeriesTitle),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppRadius.borderLg,
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                for (final point in insights.series)
                  ListTile(
                    dense: true,
                    title: Text(dayFormat.format(point.bucketStart.toLocal())),
                    subtitle: Text(
                      l10n.parentInsightsSubmittedCount(point.submittedCount),
                    ),
                    trailing: Text(
                      point.averageScore == null
                          ? '—'
                          : '${_fmt(point.averageScore!)}%',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          l10n.parentInsightsRuleBased,
          style: textTheme.bodySmall?.copyWith(color: const Color(0xFF94A3B8)),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.labelMedium?.copyWith(
      color: const Color(0xFF64748B),
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
    ),
  );
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.metric});

  final String label;
  final ParentInsightTrendMetric metric;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final value = metric.value;
    final previous = metric.previous;
    final (icon, color) = switch (metric.trend) {
      ParentInsightTrend.up => (
        Icons.trending_up_rounded,
        const Color(0xFF16A34A),
      ),
      ParentInsightTrend.down => (
        Icons.trending_down_rounded,
        const Color(0xFFDC2626),
      ),
      ParentInsightTrend.flat => (
        Icons.trending_flat_rounded,
        const Color(0xFF64748B),
      ),
    };
    return _TileFrame(
      label: label,
      tooltip: metric.formula,
      child: Row(
        children: [
          Text(
            value == null ? '—' : '${RealInsightsView._fmt(value)}%',
            style: textTheme.headlineSmall?.copyWith(
              color: const Color(0xFF0F172A),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 6),
          if (value != null) Icon(icon, size: 18, color: color),
        ],
      ),
      footer: previous == null
          ? null
          : l10n.parentInsightsPrevious('${RealInsightsView._fmt(previous)}%'),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({
    required this.label,
    required this.value,
    this.isWarning = false,
  });

  final String label;
  final int value;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return _TileFrame(
      label: label,
      child: Text(
        '$value',
        style: textTheme.headlineSmall?.copyWith(
          color: isWarning ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _TileFrame extends StatelessWidget {
  const _TileFrame({
    required this.label,
    required this.child,
    this.footer,
    this.tooltip,
  });

  final String label;
  final Widget child;
  final String? footer;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tile = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: const Color(0xFF64748B),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          child,
          if (footer != null) ...[
            const SizedBox(height: 2),
            Text(
              footer!,
              style: textTheme.labelSmall?.copyWith(
                color: const Color(0xFF94A3B8),
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ],
      ),
    );
    // Formula backend giải thích cách tính chỉ số
    return tooltip == null ? tile : Tooltip(message: tooltip!, child: tile);
  }
}
