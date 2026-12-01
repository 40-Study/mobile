import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/bloc/ai_report/child_ai_report_cubit.dart';
import 'package:study/features/parent/bloc/ai_report/child_ai_report_state.dart';
import 'package:study/features/parent/data/ai_report/child_ai_report_models.dart';
import 'package:study/features/parent/presentation/ai_report/widgets/safe_report_text.dart';
import 'package:study/features/parent/presentation/analytics/widgets/report_failure_text.dart';
import 'package:study/features/parent/presentation/analytics/widgets/report_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Báo cáo nhận xét về con (`GET /ai-report`, backend tính rule-based).
class ChildAiReportScreen extends StatelessWidget {
  const ChildAiReportScreen({super.key, this.childName});

  final String? childName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ChildAiReportCubit, ChildAiReportState>(
      builder: (context, state) {
        final cubit = context.read<ChildAiReportCubit>();
        final loading = state.status == ChildAiReportStatus.loading;
        return Scaffold(
          backgroundColor: parentReportSurface(context),
          appBar: parentReportAppBar(
            context,
            title: l10n.parentP3AiReportTitle,
            childName: childName,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                tooltip: l10n.parentP3AiReportRefresh,
                // Chặn bấm lặp khi đang tải
                onPressed: loading ? null : cubit.load,
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: RefreshIndicator(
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
          ),
        );
      },
    );
  }

  List<Widget> _content(
    BuildContext context,
    ChildAiReportState state,
    ChildAiReportCubit cubit,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final report = state.report;
    final failure = state.failure;
    if (report == null) {
      if (state.status == ChildAiReportStatus.failure && failure != null) {
        if (isParentReportUnavailable(failure)) {
          return [
            ReportEmptyState(
              icon: Icons.description_outlined,
              title: l10n.parentP3NoData,
              message: l10n.parentP3AiReportUnavailable,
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
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Column(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              Text(
                l10n.parentP3AiReportGenerating,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ];
    }
    return [
      if (state.status == ChildAiReportStatus.loading)
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: LinearProgressIndicator(),
        ),
      if (failure != null) ...[
        ReportStaleBanner(message: l10n.parentP3StaleData, onRetry: cubit.load),
        const SizedBox(height: 12),
      ],
      ChildAiReportView(report: report),
    ];
  }
}

/// Nội dung báo cáo: mức nguy cơ, tóm tắt, 4 mục, nguồn + thời điểm tạo.
class ChildAiReportView extends StatelessWidget {
  const ChildAiReportView({super.key, required this.report});

  final ChildAiReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    String pct(double v) => '${formatReportNumber(context, v)}%';
    final items = [
      (l10n.parentP3MetricAttendance, report.attendance, pct),
      (l10n.parentP3MetricAttitude, report.attitude, pct),
      (
        l10n.parentP3MetricFocus,
        report.focus,
        (double v) =>
            l10n.parentP3FocusOutOf100(formatReportNumber(context, v)),
      ),
      (l10n.parentP3MetricProgress, report.progressVsGoal, pct),
    ];
    final at = report.generatedAt;
    final locale = Localizations.localeOf(context).toString();
    final footer = [
      if (report.source == 'rule_based')
        l10n.parentP3AiReportSourceRule
      else if (report.source.isNotEmpty)
        l10n.parentP3AiReportSourceOther(report.source),
      if (at != null)
        l10n.parentP3AiReportUpdatedAt(
          DateFormat('HH:mm dd/MM/yyyy', locale).format(at.toLocal()),
        ),
    ].join(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (report.risk != ChildReportRisk.unknown) ...[
                _RiskChip(risk: report.risk),
                const SizedBox(height: 12),
              ],
              if (report.summary.isEmpty)
                Text(
                  l10n.parentP3NoData,
                  style: TextStyle(color: cs.slate500, fontSize: 14),
                )
              else
                SafeReportText(report.summary),
            ],
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, c) {
            final twoCols = c.maxWidth >= 560;
            final tiles = [
              for (final (label, metric, fmt) in items)
                _MetricTile(
                  label: label,
                  value: metric.value == null ? null : fmt(metric.value!),
                  text: metric.text,
                ),
            ];
            if (!twoCols) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final t in tiles)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: t,
                    ),
                ],
              );
            }
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final t in tiles)
                  SizedBox(width: (c.maxWidth - 10) / 2, child: t),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        if (footer.isNotEmpty)
          Text(
            footer,
            style: TextStyle(color: cs.slate600, fontSize: 12, height: 1.4),
          ),
      ],
    );
  }
}

class _RiskChip extends StatelessWidget {
  const _RiskChip({required this.risk});

  final ChildReportRisk risk;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    // Status dùng token container/onContainer của theme, luôn kèm icon + label
    final (label, icon, fg, bg) = switch (risk) {
      ChildReportRisk.high => (
        l10n.parentP3RiskHigh,
        Icons.error_outline_rounded,
        cs.onErrorContainer,
        cs.errorContainer,
      ),
      ChildReportRisk.medium => (
        l10n.parentP3RiskMedium,
        Icons.warning_amber_rounded,
        cs.onTertiaryContainer,
        cs.tertiaryContainer,
      ),
      _ => (
        l10n.parentP3RiskLow,
        Icons.check_circle_outline_rounded,
        cs.onSecondaryContainer,
        cs.secondaryContainer,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.text,
  });

  final String label;
  final String? value;
  final String text;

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
          if (value != null) ...[
            const SizedBox(height: 2),
            Text(
              value!,
              style: TextStyle(
                color: cs.slate900,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ],
          if (text.isNotEmpty) ...[
            const SizedBox(height: 4),
            SafeReportText(
              text,
              style: TextStyle(color: cs.slate700, fontSize: 13, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
