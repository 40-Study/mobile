import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';
import 'package:study/features/parent/data/models/parent_child_api_models.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/insights/widgets/insights_ui.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Tab Điểm số: chỉ số kỳ này/kỳ trước, diễn biến theo mốc, ghi chú (`GET /insights`).
class InsightsScoresTab extends StatefulWidget {
  const InsightsScoresTab({super.key, required this.childId, this.repository});

  final String childId;
  final ParentLearningRepository? repository;

  @override
  State<InsightsScoresTab> createState() => _InsightsScoresTabState();
}

class _InsightsScoresTabState extends State<InsightsScoresTab> {
  late final ParentLearningRepository _repo =
      widget.repository ??
      (diContainer.isRegistered<ParentLearningRepository>()
          ? diContainer<ParentLearningRepository>()
          : ParentLearningRepositoryImpl(
              apiClient: diContainer.isRegistered<ParentHomeApiClient>()
                  ? diContainer<ParentHomeApiClient>()
                  : null,
            ));
  ParentChildInsightsModel? _data;
  ChildReportPeriod _period = ChildReportPeriod.week;
  bool _loading = true;
  Object? _error;
  int _session = 0;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    final session = ++_session;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _repo.getChildInsights(
        widget.childId,
        period: _period.apiValue,
      );
      // Bỏ response cũ khi đã đổi kỳ
      if (mounted && session == _session) {
        setState(() {
          _data = data;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted && session == _session) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  void _onPeriodChanged(ChildReportPeriod period) {
    if (period == _period) return;
    _period = period;
    _data = null;
    _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = _data;
    final error = _error;
    return InsightTabScroll(
      onRefresh: _fetch,
      children: [
        InsightPeriodSelector(period: _period, onChanged: _onPeriodChanged),
        if (_loading && data == null)
          const InsightStateBox.loading()
        else if (error != null && data == null)
          InsightStateBox.error(
            title: parentApiErrorMessage(l10n, error),
            onRetry: _fetch,
          )
        else if (data == null || !data.hasData)
          InsightStateBox.empty(
            icon: Icons.bar_chart_rounded,
            title: l10n.parentP3NoData,
            message: l10n.parentInsightsNoDataMessage,
          )
        else ...[
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm),
              child: LinearProgressIndicator(),
            ),
          if (error != null)
            InsightStaleNote(message: l10n.parentP3StaleData, onRetry: _fetch),
          InsightsScoresView(insights: data),
        ],
      ],
    );
  }
}

/// 4 chỉ số + diễn biến + ghi chú luật backend.
class InsightsScoresView extends StatelessWidget {
  const InsightsScoresView({super.key, required this.insights});

  final ParentChildInsightsModel insights;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    String pct(double v) => '${formatReportNumber(context, v)}%';
    String? prev(double? v) =>
        v == null ? null : l10n.parentInsightsPrevious(pct(v));
    final avg = insights.averageScore;
    final att = insights.attendanceRate;
    final metrics = [
      _Metric(
        label: l10n.parentInsightsAverageScore,
        value: avg.value == null ? '—' : pct(avg.value!),
        tone: insightToneOf100(avg.value),
        footer: prev(avg.previous),
        trend: avg.value == null ? null : avg.trend,
        tooltip: avg.formula,
      ),
      _Metric(
        label: l10n.parentInsightsAttendanceRate,
        value: att.value == null ? '—' : pct(att.value!),
        tone: insightToneOf100(att.value),
        footer: prev(att.previous),
        trend: att.value == null ? null : att.trend,
        tooltip: att.formula,
      ),
      _Metric(
        label: l10n.parentInsightsSubmitted,
        value: '${insights.submittedCount}',
      ),
      _Metric(
        label: l10n.parentInsightsOverdue,
        value: '${insights.overdueCount}',
        tone: insights.overdueCount > 0 ? InsightTone.bad : InsightTone.neutral,
      ),
    ];
    final dayFormat = DateFormat('dd/MM');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            children: [
              for (var r = 0; r < metrics.length; r += 2) ...[
                if (r > 0) const Divider(height: AppSpacing.xl),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: metrics[r]),
                      VerticalDivider(
                        width: AppSpacing.lg + 1,
                        color: cs.outlineVariant,
                      ),
                      Expanded(child: metrics[r + 1]),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        InsightSection(
          title: l10n.parentInsightsNotes,
          child: insights.notes.isEmpty
              ? Text(
                  l10n.parentInsightsNoNotes,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final note in insights.notes)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('•  ', style: tt.bodyMedium),
                            Expanded(child: Text(note, style: tt.bodyMedium)),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        if (insights.series.isNotEmpty)
          InsightSection(
            title: l10n.parentInsightsSeries,
            child: AppRowGroup(
              surface: false,
              indent: 0,
              children: [
                for (final p in insights.series)
                  AppListRow(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    title: dayFormat.format(p.bucketStart.toLocal()),
                    subtitle: l10n.parentInsightsSubmittedCount(
                      p.submittedCount,
                    ),
                    trailing: InsightValueText(
                      p.averageScore == null ? '—' : pct(p.averageScore!),
                      tone: insightToneOf100(p.averageScore),
                    ),
                  ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: Text(
            l10n.parentInsightsRuleBased,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    this.tone = InsightTone.neutral,
    this.footer,
    this.trend,
    this.tooltip,
  });

  final String label;
  final String value;
  final InsightTone tone;
  final String? footer;
  final ParentInsightTrend? trend;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final trendIcon = switch (trend) {
      ParentInsightTrend.up => Icons.trending_up_rounded,
      ParentInsightTrend.down => Icons.trending_down_rounded,
      ParentInsightTrend.flat => Icons.trending_flat_rounded,
      null => null,
    };
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        Row(
          children: [
            Flexible(
              child: Text(
                value,
                style: tt.headlineSmall?.copyWith(
                  color: insightToneColor(context, tone),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (trendIcon != null) ...[
              AppSpacing.hGap4,
              Icon(trendIcon, size: 18, color: cs.onSurfaceVariant),
            ],
          ],
        ),
        if (footer != null)
          Text(
            footer!,
            style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
          ),
      ],
    );
    // Formula backend giải thích cách tính chỉ số
    return tooltip == null ? body : Tooltip(message: tooltip!, child: body);
  }
}
