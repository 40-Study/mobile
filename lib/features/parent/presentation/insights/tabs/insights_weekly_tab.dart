import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/insights_inbox/family_insights_inbox_bloc.dart';
import 'package:study/features/parent/bloc/insights_inbox/family_insights_inbox_event.dart';
import 'package:study/features/parent/bloc/insights_inbox/family_insights_inbox_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/data/models/parent_session_time.dart';
import 'package:study/features/parent/presentation/insights/widgets/insights_ui.dart';
import 'package:study/features/parent/presentation/widgets/parent_preview_data_banner.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Khoảng ngày kỳ insight theo giờ VN; `to` là nửa đêm sau ngày cuối.
@visibleForTesting
String insightRangeText(DateTime from, DateTime to) {
  final format = DateFormat('dd/MM');
  final first = ParentSessionTime.vnDay(from);
  final last = ParentSessionTime.vnDay(to).subtract(const Duration(days: 1));
  return '${format.format(first)} – ${format.format(last)}';
}

/// Tab Theo tuần: nhận xét định kỳ của con đang chọn (không có lọc con).
class InsightsWeeklyTab extends StatelessWidget {
  const InsightsWeeklyTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<FamilyInsightsInboxBloc, FamilyInsightsInboxState>(
      builder: (context, state) {
        final bloc = context.read<FamilyInsightsInboxBloc>();
        Future<void> refresh() async {
          bloc.add(const FamilyInsightsInboxRefreshed());
          await bloc.stream.firstWhere(
            (s) =>
                (s is FamilyInsightsInboxSuccess && !s.isRefreshing) ||
                s is FamilyInsightsInboxFailure,
          );
        }

        return InsightTabScroll(
          onRefresh: refresh,
          children: switch (state) {
            FamilyInsightsInboxInitial() ||
            FamilyInsightsInboxLoading() => [const InsightStateBox.loading()],
            FamilyInsightsInboxFailure(:final failure) => [
              InsightStateBox.error(
                title: l10n.parentAnalyticsLoadFailed,
                message: _failureText(
                  l10n,
                  failure,
                  fallback: l10n.parentPleaseTryAgain,
                ),
                onRetry: () => bloc.add(const FamilyInsightsInboxRefreshed()),
              ),
            ],
            FamilyInsightsInboxSuccess() => _success(context, state, bloc),
          },
        );
      },
    );
  }

  static String _failureText(
    AppLocalizations l10n,
    Failure failure, {
    required String fallback,
  }) => switch (failure) {
    NetworkFailure() => l10n.parentNetworkErrorRetry,
    UnauthorizedFailure() => l10n.parentSessionExpired,
    ServerFailure() || CacheFailure() || UnknownFailure() => fallback,
  };

  List<Widget> _success(
    BuildContext context,
    FamilyInsightsInboxSuccess state,
    FamilyInsightsInboxBloc bloc,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final items = state.insights;
    final isPreview = items.isNotEmpty && items.every((i) => i.isPreview);
    return [
      if (isPreview)
        const ParentPreviewDataBanner(
          margin: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
        ),
      if (state.refreshFailure case final failure?)
        InsightStaleNote(
          message: _failureText(
            l10n,
            failure,
            fallback: l10n.parentInboxRefreshFailed,
          ),
          onRetry: () => bloc.add(const FamilyInsightsInboxRefreshed()),
        ),
      if (items.isEmpty)
        InsightStateBox.empty(
          icon: Icons.inbox_outlined,
          title: l10n.parentInboxEmptyTitle,
          message: l10n.parentInboxEmptyMessage,
        )
      else
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0)
            const Divider(
              height: 1,
              indent: AppSpacing.lg,
              endIndent: AppSpacing.lg,
            ),
          InsightWeeklyEntry(item: items[i]),
        ],
    ];
  }
}

/// Một nhận xét: khoảng ngày, loại (chữ màu), mô tả, chỉ số, lời GV.
class InsightWeeklyEntry extends StatelessWidget {
  const InsightWeeklyEntry({super.key, required this.item});

  final FamilyInsightItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final (tag, tone, icon) = switch (item.category) {
      FamilyInsightCategory.breakthrough => (
        l10n.parentInsightBreakthrough,
        InsightTone.good,
        Icons.trending_up_rounded,
      ),
      FamilyInsightCategory.attention => (
        l10n.parentInsightAttention,
        InsightTone.warn,
        Icons.priority_high_rounded,
      ),
      FamilyInsightCategory.reward => (
        l10n.parentInsightReward,
        InsightTone.neutral,
        Icons.emoji_events_outlined,
      ),
    };
    final tagColor = tone == InsightTone.neutral
        ? cs.primary
        : insightToneColor(context, tone);
    final description = item.description.isEmpty && item.period != null
        ? l10n.parentInsightsNoNotes
        : item.description;
    final subtitle = switch (item.period) {
      FamilyInsightPeriod.week => l10n.parentInsightsPeriodWeek,
      FamilyInsightPeriod.month => l10n.parentInsightsPeriodMonth,
      null => item.subjectOrSkill,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [_timeText(), subtitle].where((s) => s.isNotEmpty).join(' · '),
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          AppSpacing.vGap4,
          Row(
            children: [
              Icon(icon, size: 16, color: tagColor),
              AppSpacing.hGap4,
              Flexible(
                child: Text(
                  tag,
                  style: tt.labelLarge?.copyWith(
                    color: tagColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (item.title.isNotEmpty) ...[
            AppSpacing.vGap4,
            Text(item.title, style: tt.titleSmall),
          ],
          AppSpacing.vGap4,
          Text(description, style: tt.bodyMedium),
          if (item.metrics.isNotEmpty) ...[
            AppSpacing.vGap8,
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.xs,
              children: [
                for (final m in item.metrics) _MetricInline(metric: m),
              ],
            ),
          ],
          if (item.teacherQuote case final quote?) ...[
            AppSpacing.vGap8,
            Text(
              '"$quote"',
              style: tt.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          if (item.streakInfo case final streak?) ...[
            AppSpacing.vGap8,
            Text(
              l10n.parentInsightsStreakDays(streak.currentDays),
              style: tt.labelLarge?.copyWith(color: context.tokens.streak),
            ),
          ],
        ],
      ),
    );
  }

  String _timeText() {
    final from = item.rangeFrom;
    final to = item.rangeTo;
    if (item.timeAgoText.isNotEmpty || from == null || to == null) {
      return item.timeAgoText;
    }
    return insightRangeText(from, to);
  }
}

class _MetricInline extends StatelessWidget {
  const _MetricInline({required this.metric});

  final InsightMetric metric;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final label = switch (metric.kind) {
      InsightMetricKind.averageScore => l10n.parentInsightsAverageScore,
      InsightMetricKind.attendanceRate => l10n.parentInsightsAttendanceRate,
      InsightMetricKind.submittedCount => l10n.parentInsightsSubmitted,
      InsightMetricKind.overdueCount => l10n.parentInsightsOverdue,
      null => metric.label,
    };
    final alert =
        metric.kind == InsightMetricKind.overdueCount && !metric.isPositive;
    final denied = !metric.denied
        ? null
        : metric.kind == InsightMetricKind.attendanceRate
        ? l10n.parentP1InsightAttendanceDenied
        : l10n.parentP1InsightGradesDenied;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: metric.value,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: alert ? cs.error : cs.onSurface,
            ),
          ),
          if (metric.delta case final delta?)
            TextSpan(
              text: ' $delta',
              style: TextStyle(
                color: insightToneColor(
                  context,
                  metric.isPositive ? InsightTone.good : InsightTone.bad,
                ),
              ),
            ),
          TextSpan(text: ' $label'),
          if (denied != null) TextSpan(text: ' · $denied'),
        ],
      ),
      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
    );
  }
}
