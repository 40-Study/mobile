import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/bloc/analytics/child_focus_cubit.dart';
import 'package:study/features/parent/bloc/analytics/child_focus_state.dart';
import 'package:study/features/parent/data/analytics/child_focus_models.dart';
import 'package:study/features/parent/presentation/insights/widgets/focus_charts.dart';
import 'package:study/features/parent/presentation/insights/widgets/insights_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Tab Thời gian: phút học + điểm tập trung (`GET /focus`).
class InsightsTimeTab extends StatelessWidget {
  const InsightsTimeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChildFocusCubit, ChildFocusState>(
      builder: (context, state) {
        final cubit = context.read<ChildFocusCubit>();
        return InsightTabScroll(
          onRefresh: cubit.load,
          children: [
            InsightPeriodSelector(
              period: state.period,
              onChanged: cubit.periodChanged,
            ),
            ..._content(context, state, cubit),
          ],
        );
      },
    );
  }

  List<Widget> _content(
    BuildContext context,
    ChildFocusState state,
    ChildFocusCubit cubit,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final data = state.data;
    final failure = state.failure;
    if (data == null) {
      if (state.status == ChildFocusStatus.failure && failure != null) {
        if (isParentReportUnavailable(failure)) {
          return [
            InsightStateBox.empty(
              icon: Icons.insights_outlined,
              title: l10n.parentP3NoData,
              message: l10n.parentP3NoFocusDataHint,
              onRetry: cubit.load,
            ),
          ];
        }
        return [
          InsightStateBox.error(
            title: parentReportFailureText(l10n, failure),
            onRetry: cubit.load,
          ),
        ];
      }
      return const [InsightStateBox.loading()];
    }
    return [
      if (state.status == ChildFocusStatus.loading)
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.sm),
          child: LinearProgressIndicator(),
        ),
      if (failure != null)
        InsightStaleNote(message: l10n.parentP3StaleData, onRetry: cubit.load),
      if (data.isEmpty)
        InsightStateBox.empty(
          icon: Icons.insights_outlined,
          title: l10n.parentP3NoData,
          message: l10n.parentP3NoFocusDataHint,
        )
      else
        InsightsFocusView(series: data),
    ];
  }
}

/// Tóm tắt, 2 biểu đồ tách (không dual-axis), chi tiết theo mốc.
class InsightsFocusView extends StatelessWidget {
  const InsightsFocusView({super.key, required this.series});

  final ChildFocusSeries series;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final labels = [
      for (final p in series.points) DateFormat('dd/MM').format(p.bucketStart),
    ];
    final avg = series.averageFocus;
    String score(double? v) => v == null
        ? l10n.parentP3NoScore
        : l10n.parentP3FocusOutOf100(formatReportNumber(context, v));
    const gutter = EdgeInsets.symmetric(horizontal: AppSpacing.lg);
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
          child: AppStatStrip(
            stats: [
              AppStat(
                value: formatStudyMinutes(l10n, series.totalMinutes),
                label: l10n.parentP3TotalMinutes,
              ),
              AppStat(
                value: score(avg),
                label: l10n.parentP3AverageFocus,
                color: insightToneColor(context, insightToneOf100(avg)),
              ),
            ],
          ),
        ),
        InsightSection(
          title: l10n.parentP3StudyMinutesTitle,
          // Danh sách bên dưới là bản đọc được cho screen reader
          child: ExcludeSemantics(
            child: StudyMinutesBarChart(
              values: [for (final p in series.points) p.studyMinutes],
              labels: labels,
            ),
          ),
        ),
        InsightSection(
          title: l10n.parentP3FocusScoreTitle,
          child: series.hasFocusScore
              ? ExcludeSemantics(
                  child: FocusScoreLineChart(
                    values: [for (final p in series.points) p.focusScore],
                    labels: labels,
                  ),
                )
              : Text(
                  l10n.parentP3NoFocusScore,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
        ),
        InsightSection(
          title: l10n.parentInsightsByBucket,
          child: AppRowGroup(
            surface: false,
            indent: 0,
            children: [
              for (var i = 0; i < series.points.length; i++)
                MergeSemantics(
                  child: AppListRow(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    title: labels[i],
                    subtitle: formatStudyMinutes(
                      l10n,
                      series.points[i].studyMinutes,
                    ),
                    trailing: InsightValueText(
                      score(series.points[i].focusScore),
                      tone: insightToneOf100(series.points[i].focusScore),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: gutter.copyWith(top: AppSpacing.md),
          child: Text(
            l10n.parentP3FocusNote,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
