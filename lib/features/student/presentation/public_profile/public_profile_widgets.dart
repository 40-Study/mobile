import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/public_profile/public_profile_models.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/utils/network_failure_text.dart';

String publicProfileDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date.toLocal());

String publicLookupFailureText(AppLocalizations l10n, Failure? failure) =>
    switch (failure) {
      NetworkFailure() => networkFailureText(l10n, failure),
      UnauthorizedFailure() => l10n.studentSessionExpired,
      _ => l10n.errorUnknown,
    };

class PublicLookupError extends StatelessWidget {
  const PublicLookupError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => CommunityErrorBlock(
    message: message,
    retryLabel: AppLocalizations.of(context)!.tryAgainButton,
    onRetry: onRetry,
  );
}

/// Lưới ô hoạt động theo ngày (15 cột), độ đậm `primary` theo số hoạt động.
class ActivityHeatmap extends StatelessWidget {
  const ActivityHeatmap({super.key, required this.activity});

  final List<PublicProfileActivity> activity;

  static const int _columns = 15;
  static const double _gap = 3;

  /// Độ đậm `primary` cho 4 mức; mức 0 dùng nền track.
  static const List<double> _alphas = [0.3, 0.55, 0.8, 1];

  static DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final counts = <DateTime, int>{};
    for (final item in activity) {
      final day = _day(item.date);
      counts[day] = (counts[day] ?? 0) + item.count;
    }
    final days = counts.keys.toList()..sort();
    final last = days.last;
    // Ít nhất 30 ô (2 hàng), làm tròn theo hàng, tối đa 6 hàng.
    final span = last.difference(days.first).inDays + 1;
    final cells = math.min(
      _columns * 6,
      math.max(_columns * 2, (span / _columns).ceil() * _columns),
    );
    final maxCount = counts.values.fold<int>(0, math.max);
    Color colorOf(int count) {
      if (count <= 0 || maxCount <= 0) return cs.surfaceContainerHighest;
      final level = math.min(
        _alphas.length - 1,
        ((count / maxCount) * _alphas.length).ceil() - 1,
      );
      return cs.primary.withValues(alpha: _alphas[level]);
    }

    final caption = tt.labelSmall?.copyWith(color: cs.onSurfaceVariant);
    return Column(
      key: const ValueKey('public_profile_activity_heatmap'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.studentPublicProfileDailyActivity.toUpperCase(),
          style: caption?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (context, constraints) {
            final size =
                (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
            return Wrap(
              spacing: _gap,
              runSpacing: _gap,
              children: [
                for (var i = cells - 1; i >= 0; i--)
                  () {
                    final day = last.subtract(Duration(days: i));
                    final count = counts[day] ?? 0;
                    final label =
                        '${publicProfileDate(context, day)}: '
                        '${l10n.studentPublicProfileActivityCount(count)}';
                    return Tooltip(
                      message: label,
                      triggerMode: TooltipTriggerMode.tap,
                      child: Semantics(
                        container: true,
                        label: label,
                        excludeSemantics: true,
                        child: Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            color: colorOf(count),
                            borderRadius: BorderRadius.circular(
                              AppRadius.xs - 1,
                            ),
                          ),
                        ),
                      ),
                    );
                  }(),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(l10n.less, style: caption),
              for (final color in [
                cs.surfaceContainerHighest,
                for (final a in _alphas) cs.primary.withValues(alpha: a),
              ])
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(left: _gap),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              const SizedBox(width: AppSpacing.xs),
              Text(l10n.more, style: caption),
            ],
          ),
        ),
      ],
    );
  }
}
