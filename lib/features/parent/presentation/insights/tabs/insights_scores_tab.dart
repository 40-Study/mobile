import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';
import 'package:study/features/parent/data/models/parent_child_api_models.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/insights/widgets/insights_ui.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/features/parent/presentation/widgets/parent_summary_block.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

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

/// Khối tóm tắt (điểm TB · chuyên cần · quá hạn) + diễn biến + ghi chú.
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
    final dayFormat = DateFormat('dd/MM');
    // Kỳ trước của điểm TB / chuyên cần gộp vào dòng phụ
    final subtitle = [
      l10n.parentInsightsSubmittedCount(insights.submittedCount),
      ?prev(avg.previous),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ParentSummaryBlock(
          title: l10n.parentInsightsTabScores,
          subtitle: subtitle,
          stats: [
            ParentSummaryStat(
              value: avg.value == null ? null : pct(avg.value!),
              label: l10n.parentInsightsAverageScore,
              tone: parentToneOfInsight(insightToneOf100(avg.value)),
            ),
            ParentSummaryStat(
              value: att.value == null ? null : pct(att.value!),
              label: l10n.parentInsightsAttendanceRate,
              tone: parentToneOfInsight(insightToneOf100(att.value)),
            ),
            ParentSummaryStat(
              value: '${insights.overdueCount}',
              label: l10n.parentInsightsOverdue,
              tone: insights.overdueCount > 0
                  ? ParentTone.danger
                  : ParentTone.neutral,
            ),
          ],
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
            flush: true,
            child: ParentStatusRows(
              children: [
                for (final p in insights.series)
                  ParentStatusRow(
                    title: dayFormat.format(p.bucketStart.toLocal()),
                    subtitle: l10n.parentInsightsSubmittedCount(
                      p.submittedCount,
                    ),
                    tone: parentToneOfInsight(insightToneOf100(p.averageScore)),
                    trailingLabel: p.averageScore == null
                        ? '—'
                        : pct(p.averageScore!),
                  ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            kParentSectionHPadding,
            AppSpacing.md,
            kParentSectionHPadding,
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
