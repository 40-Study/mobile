import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/data/evaluations/session_evaluation_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'session_evaluation_labels.dart';

/// Thân màn chi tiết đánh giá: điểm tổng, thành phần, nhận xét AI, chỉ số.
/// Không tự cuộn để màn phụ huynh nhúng vào ListView của mình.
class SessionEvaluationBody extends StatelessWidget {
  const SessionEvaluationBody({
    super.key,
    required this.detail,
    this.padding = AppSpacing.paddingHorizontalLg,
  });

  final SessionEvaluationDetail detail;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final item = detail.item;
    final hasFeedback = item.headline.isNotEmpty || item.summary.isNotEmpty;
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SessionEvaluationOverall(item: item),
          _Section(
            title: l10n.studentEvalComponents,
            child: Column(
              children: [
                SessionEvaluationScoreBar(
                  label: l10n.studentEvalFocus,
                  score: item.focusScore,
                ),
                SessionEvaluationScoreBar(
                  label: l10n.studentEvalEngagement,
                  score: item.engagementScore,
                ),
                SessionEvaluationScoreBar(
                  label: l10n.studentEvalComprehension,
                  score: item.comprehensionScore,
                ),
                SessionEvaluationScoreBar(
                  label: l10n.studentEvalDiscipline,
                  score: item.disciplineScore,
                ),
              ],
            ),
          ),
          if (hasFeedback)
            _Section(
              title: l10n.studentEvalFeedback,
              child: _Feedback(headline: item.headline, summary: item.summary),
            ),
          _Section(
            title: l10n.studentEvalMetrics,
            child: SessionEvaluationMetricList(detail: detail),
          ),
        ],
      ),
    );
  }
}

/// Điểm tổng to + mức, kèm dòng "tiêu đề · loại ngày".
class SessionEvaluationOverall extends StatelessWidget {
  const SessionEvaluationOverall({super.key, required this.item});

  final SessionEvaluationItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final source = switch (item.source) {
      SessionEvaluationSource.video => l10n.studentEvalSourceVideo,
      SessionEvaluationSource.live => l10n.studentEvalSourceLive,
      SessionEvaluationSource.unknown => '',
    };
    final date = DateFormat('dd/MM', l10n.localeName).format(item.startedAt);
    final context0 = [
      item.displayTitle,
      [source, date].where((s) => s.isNotEmpty).join(' '),
    ].where((s) => s.isNotEmpty).join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: '${l10n.studentEvalOverall}: ${item.overallScore}',
          excludeSemantics: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.overallScore}',
                      style: tt.displaySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      l10n.studentEvalOverall,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              AppSpacing.hGap16,
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: SessionEvaluationBandChip(item.band),
              ),
            ],
          ),
        ),
        if (context0.isNotEmpty) ...[
          AppSpacing.vGap4,
          Text(
            context0,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

/// Thanh ngang 1 điểm thành phần; null = chưa đủ dữ liệu, chỉ hiện "Chưa có".
class SessionEvaluationScoreBar extends StatelessWidget {
  const SessionEvaluationScoreBar({
    super.key,
    required this.label,
    required this.score,
  });

  final String label;
  final int? score;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final value = score;
    final valueText = value == null ? l10n.studentEvalNoScore : '$value';
    return Semantics(
      label: '$label: $valueText',
      excludeSemantics: true,
      child: Padding(
        padding: AppSpacing.paddingVerticalSm,
        child: Row(
          children: [
            Expanded(flex: 3, child: Text(label, style: tt.bodyMedium)),
            AppSpacing.hGap8,
            Expanded(
              flex: 5,
              child: AppProgressBar(
                value: (value ?? 0) / 100,
                height: AppSpacing.sm,
                color: value != null && value >= 80
                    ? context.tokens.success
                    : cs.primary,
              ),
            ),
            AppSpacing.hGap8,
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: AppSpacing.xl),
              child: Text(
                valueText,
                textAlign: TextAlign.end,
                style: value == null
                    ? tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)
                    : tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chỉ số thô theo nguồn: video có số lần tua, livestream có trễ/sớm + chat.
class SessionEvaluationMetricList extends StatelessWidget {
  const SessionEvaluationMetricList({super.key, required this.detail});

  final SessionEvaluationDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final item = detail.item;
    final m = detail.metrics;
    final rows = <(String, String)>[
      (
        l10n.studentEvalActiveTime,
        l10n.studentEvalMinutesOf(
          (item.activeSeconds / 60).round(),
          (item.durationSeconds / 60).round(),
        ),
      ),
      if (item.source == SessionEvaluationSource.video)
        (l10n.studentEvalRewinds, '${m.rewindCount}'),
      if (item.source == SessionEvaluationSource.live) ...[
        (
          l10n.studentEvalLateEarly,
          l10n.studentEvalLateEarlyValue(
            m.joinedLateMinutes,
            m.leftEarlyMinutes,
          ),
        ),
        (l10n.studentEvalChatMessages, '${m.chatMessagesCount}'),
      ],
    ];
    return AppRowGroup(
      surface: false,
      indent: 0,
      children: [
        for (final (label, value) in rows)
          SessionEvaluationKeyValue(label: label, value: value),
      ],
    );
  }
}

/// Dòng nhãn – giá trị phẳng, giá trị in đậm bên phải.
class SessionEvaluationKeyValue extends StatelessWidget {
  const SessionEvaluationKeyValue({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.xxxl),
        child: Padding(
          padding: AppSpacing.paddingVerticalSm,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
              AppSpacing.hGap12,
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: tt.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: valueColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.headline, required this.summary});

  final String headline;
  final String summary;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (headline.isNotEmpty)
          Text(
            headline,
            style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        if (headline.isNotEmpty && summary.isNotEmpty) AppSpacing.vGap4,
        if (summary.isNotEmpty)
          Text(summary, style: tt.bodyMedium?.copyWith(height: 1.5)),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
          ),
          AppSpacing.vGap8,
          child,
        ],
      ),
    );
  }
}
