import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/bloc/analytics/child_focus_cubit.dart';
import 'package:study/features/parent/bloc/analytics/child_focus_state.dart';
import 'package:study/features/parent/data/analytics/child_focus_models.dart';
import 'package:study/features/parent/presentation/analytics/widgets/focus_charts.dart';
import 'package:study/features/parent/presentation/analytics/widgets/report_failure_text.dart';
import 'package:study/features/parent/presentation/analytics/widgets/report_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// B3: thời gian học + điểm tập trung của con (`GET /focus`).
class ChildAnalyticsScreen extends StatelessWidget {
  const ChildAnalyticsScreen({super.key, this.childName});

  final String? childName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: parentReportSurface(context),
      appBar: parentReportAppBar(
        context,
        title: l10n.parentP3AnalyticsTitle,
        childName: childName,
      ),
      body: BlocBuilder<ChildFocusCubit, ChildFocusState>(
        builder: (context, state) {
          final cubit = context.read<ChildFocusCubit>();
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                ReportPeriodSelector(
                  period: state.period,
                  onChanged: cubit.periodChanged,
                ),
                const SizedBox(height: 16),
                ..._content(context, state, cubit),
              ],
            ),
          );
        },
      ),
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
            ReportEmptyState(
              icon: Icons.insights_outlined,
              title: l10n.parentP3NoData,
              message: l10n.parentP3NoFocusDataHint,
              onRetry: cubit.load,
            ),
          ];
        }
        return [
          ReportErrorState(
            message: parentReportFailureText(l10n, failure),
            onRetry: cubit.load,
          ),
        ];
      }
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    return [
      if (state.status == ChildFocusStatus.loading)
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: LinearProgressIndicator(),
        ),
      if (failure != null) ...[
        ReportStaleBanner(message: l10n.parentP3StaleData, onRetry: cubit.load),
        const SizedBox(height: 12),
      ],
      if (data.isEmpty)
        ReportEmptyState(
          icon: Icons.insights_outlined,
          title: l10n.parentP3NoData,
          message: l10n.parentP3NoFocusDataHint,
        )
      else
        ChildFocusOverview(series: data),
    ];
  }
}

/// Nội dung khi có số liệu: tóm tắt, 2 biểu đồ tách (không dual-axis), bảng.
class ChildFocusOverview extends StatelessWidget {
  const ChildFocusOverview({super.key, required this.series});

  final ChildFocusSeries series;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final labels = [
      for (final p in series.points) DateFormat('dd/MM').format(p.bucketStart),
    ];
    final avg = series.averageFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final tiles = [
              _SummaryTile(
                label: l10n.parentP3TotalMinutes,
                value: formatStudyMinutes(l10n, series.totalMinutes),
              ),
              _SummaryTile(
                label: l10n.parentP3AverageFocus,
                value: avg == null
                    ? l10n.parentP3NoScore
                    : l10n.parentP3FocusOutOf100(
                        formatReportNumber(context, avg),
                      ),
              ),
            ];
            // Màn hẹp + chữ to: xếp dọc để không tràn
            final narrow =
                c.maxWidth < 360 ||
                MediaQuery.textScalerOf(context).scale(1) > 1.5;
            return narrow
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [tiles[0], const SizedBox(height: 10), tiles[1]],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: tiles[0]),
                      const SizedBox(width: 10),
                      Expanded(child: tiles[1]),
                    ],
                  );
          },
        ),
        const SizedBox(height: 14),
        ReportCard(
          title: l10n.parentP3StudyMinutesTitle,
          // Bảng bên dưới là bản đọc được cho screen reader
          child: ExcludeSemantics(
            child: StudyMinutesBarChart(
              values: [for (final p in series.points) p.studyMinutes],
              labels: labels,
            ),
          ),
        ),
        const SizedBox(height: 14),
        ReportCard(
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
                  style: TextStyle(color: cs.slate500, fontSize: 13),
                ),
        ),
        const SizedBox(height: 14),
        ReportCard(
          title: l10n.parentP3ByBucketTitle,
          child: Column(
            children: [
              for (var i = 0; i < series.points.length; i++)
                _BucketRow(label: labels[i], point: series.points[i]),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.parentP3FocusNote,
          style: TextStyle(color: cs.slate600, fontSize: 12, height: 1.4),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: parentReportCardColor(context),
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: cs.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: cs.slate500,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: cs.slate900,
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _BucketRow extends StatelessWidget {
  const _BucketRow({required this.label, required this.point});

  final String label;
  final ChildFocusPoint point;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final score = point.focusScore;
    final minutes = formatStudyMinutes(l10n, point.studyMinutes);
    final scoreText = score == null
        ? l10n.parentP3NoScore
        : l10n.parentP3FocusOutOf100(formatReportNumber(context, score));
    // Đọc cả hàng (mốc + phút + điểm) thành 1 node cho screen reader
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              // Co giãn theo text scale để "dd/MM" không vỡ dòng
              width: MediaQuery.textScalerOf(context).scale(56),
              child: Text(
                label,
                style: TextStyle(
                  color: cs.slate700,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            Expanded(
              child: Text(
                minutes,
                style: TextStyle(color: cs.slate700, fontSize: 13),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                scoreText,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: score == null ? cs.slate600 : cs.slate900,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
