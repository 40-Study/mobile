import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/bloc/ai_report/child_ai_report_cubit.dart';
import 'package:study/features/parent/bloc/ai_report/child_ai_report_state.dart';
import 'package:study/features/parent/data/ai_report/child_ai_report_models.dart';
import 'package:study/features/parent/presentation/insights/widgets/insights_ui.dart';
import 'package:study/features/parent/presentation/insights/widgets/safe_report_text.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Tab Nhận xét: báo cáo `GET /ai-report` (rule-based) của con đang chọn.
class InsightsReportTab extends StatelessWidget {
  const InsightsReportTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ChildAiReportCubit, ChildAiReportState>(
      builder: (context, state) {
        final cubit = context.read<ChildAiReportCubit>();
        return InsightTabScroll(
          onRefresh: cubit.load,
          children: [
            Row(
              children: [
                Expanded(
                  child: InsightPeriodSelector(
                    period: state.period,
                    onChanged: cubit.periodChanged,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    top: AppSpacing.md,
                    right: AppSpacing.xs,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: l10n.parentP3AiReportRefresh,
                    // Chặn bấm lặp khi đang tải
                    onPressed: state.status == ChildAiReportStatus.loading
                        ? null
                        : cubit.load,
                  ),
                ),
              ],
            ),
            ..._content(context, state, cubit),
          ],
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
            InsightStateBox.empty(
              icon: Icons.description_outlined,
              title: l10n.parentP3NoData,
              message: l10n.parentP3AiReportUnavailable,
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
      return [
        InsightStateBox.loading(message: l10n.parentP3AiReportGenerating),
      ];
    }
    return [
      if (state.status == ChildAiReportStatus.loading)
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.sm),
          child: LinearProgressIndicator(),
        ),
      if (failure != null)
        InsightStaleNote(message: l10n.parentP3StaleData, onRetry: cubit.load),
      InsightsReportView(report: report),
    ];
  }
}

/// Nội dung báo cáo: mức nguy cơ, 4 tiêu chí, nhận xét chung, nguồn.
class InsightsReportView extends StatelessWidget {
  const InsightsReportView({super.key, required this.report});

  final ChildAiReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    String pct(double v) => '${formatReportNumber(context, v)}%';
    final criteria = [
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
    final source = switch (report.source) {
      'rule_based' => l10n.parentP3AiReportSourceRule,
      '' => null,
      final s => l10n.parentP3AiReportSourceOther(s),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (at != null)
                Text(
                  l10n.parentP3AiReportUpdatedAt(
                    DateFormat('HH:mm dd/MM/yyyy', locale).format(at.toLocal()),
                  ),
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              if (report.risk != ChildReportRisk.unknown) ...[
                AppSpacing.vGap4,
                _RiskText(risk: report.risk),
              ],
            ],
          ),
        ),
        InsightSection(
          title: l10n.parentInsightsCriteria,
          child: AppRowGroup(
            surface: false,
            indent: 0,
            children: [
              for (final (label, metric, fmt) in criteria)
                AppListRow(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  title: label,
                  subtitle: metric.text,
                  trailing: metric.value == null
                      ? null
                      : InsightValueText(
                          fmt(metric.value!),
                          tone: insightToneOf100(metric.value),
                        ),
                ),
            ],
          ),
        ),
        InsightSection(
          title: l10n.parentInsightsSummary,
          child: report.summary.isEmpty
              ? Text(
                  l10n.parentP3NoData,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                )
              : SafeReportText(report.summary),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          child: OutlinedButton.icon(
            onPressed: () => openParentTeacherContacts(context),
            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
            label: Text(l10n.parentP5MessageTeacher),
          ),
        ),
        if (source != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: Text(
              source,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}

class _RiskText extends StatelessWidget {
  const _RiskText({required this.risk});

  final ChildReportRisk risk;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Màu chỉ ở chấm + chữ, kèm icon cho người mù màu
    final (label, icon, tone) = switch (risk) {
      ChildReportRisk.high => (
        l10n.parentP3RiskHigh,
        Icons.error_outline_rounded,
        InsightTone.bad,
      ),
      ChildReportRisk.medium => (
        l10n.parentP3RiskMedium,
        Icons.warning_amber_rounded,
        InsightTone.warn,
      ),
      _ => (
        l10n.parentP3RiskLow,
        Icons.check_circle_outline_rounded,
        InsightTone.good,
      ),
    };
    final color = insightToneColor(context, tone);
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        AppSpacing.hGap8,
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
