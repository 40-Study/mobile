import 'package:flutter/material.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/l10n/app_localizations.dart';

import 'payment_formatters.dart';

/// Tổng quan học phí tính từ đơn thật: đã thanh toán / chờ / quá hạn.
class TuitionSummaryCard extends StatelessWidget {
  const TuitionSummaryCard({
    super.key,
    required this.summary,
    this.partial = false,
  });

  final ParentTuitionSummary summary;

  /// true = chỉ tính trang đơn đầu tiên
  final bool partial;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final tiles = [
      _Metric(
        label: l10n.parentP4SummaryPaid,
        amount: summary.paidAmount,
        count: summary.paidCount,
        tone: TuitionTone.success,
        icon: Icons.check_circle_rounded,
      ),
      _Metric(
        label: l10n.parentP4SummaryPending,
        amount: summary.pendingAmount,
        count: summary.pendingCount,
        tone: TuitionTone.warning,
        icon: Icons.schedule_rounded,
      ),
      _Metric(
        label: l10n.parentP4SummaryOverdue,
        amount: summary.overdueAmount,
        count: summary.overdueCount,
        tone: TuitionTone.error,
        icon: Icons.error_outline_rounded,
      ),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet_rounded,
                size: 18,
                color: cs.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.parentP4SummaryTitle,
                  style: tt.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              // Màn hẹp / chữ to → xếp dọc để không tràn
              final scale = MediaQuery.textScalerOf(context).scale(1);
              final stacked = constraints.maxWidth / scale < 420;
              if (stacked) {
                return Column(
                  children: [
                    for (final t in tiles) ...[
                      _MetricTile(metric: t),
                      if (t != tiles.last) const SizedBox(height: 8),
                    ],
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final t in tiles) ...[
                    Expanded(child: _MetricTile(metric: t)),
                    if (t != tiles.last) const SizedBox(width: 8),
                  ],
                ],
              );
            },
          ),
          if (summary.reconcilingCount > 0) ...[
            const SizedBox(height: 10),
            Text(
              l10n.parentP4ReconcilingNote(summary.reconcilingCount),
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
          if (partial) ...[
            const SizedBox(height: 10),
            Text(
              l10n.parentP4SummaryPartial,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

class _Metric {
  const _Metric({
    required this.label,
    required this.amount,
    required this.count,
    required this.tone,
    required this.icon,
  });

  final String label;
  final double amount;
  final int count;
  final TuitionTone tone;
  final IconData icon;
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.metric});

  final _Metric metric;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final colors = tuitionTone(context, metric.tone);
    final accent = colors.foreground;
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(metric.icon, size: 15, color: accent),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            metric.label,
            style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      ],
    );
    final value = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          formatVnd(metric.amount),
          style: tt.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: accent,
          ),
        ),
        Text(
          l10n.parentP4OrderCount(metric.count),
          style: tt.labelSmall?.copyWith(
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [label, const SizedBox(height: 6), value],
      ),
    );
  }
}
