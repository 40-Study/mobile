import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Nền màn phụ huynh: tint primary nhẹ như màn Insights.
Color parentReportSurface(BuildContext context) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  return Color.alphaBlend(
    cs.primary.withValues(
      alpha: theme.brightness == Brightness.light ? 0.045 : 0.065,
    ),
    cs.surfaceContainer,
  );
}

Color parentReportCardColor(BuildContext context) {
  // Light = trắng, dark = surface thấp nhất của theme
  return Theme.of(context).colorScheme.surfaceContainerLowest;
}

/// "1 giờ 5 phút" / "45 phút".
String formatStudyMinutes(AppLocalizations l10n, int minutes) {
  if (minutes < 60) return l10n.parentP3MinutesValue(minutes);
  return l10n.parentP3HoursMinutesValue(minutes ~/ 60, minutes % 60);
}

/// Số 1 chữ số thập phân theo locale (87,5 / 87.5).
String formatReportNumber(BuildContext context, double value) => NumberFormat(
  '#,##0.#',
  Localizations.localeOf(context).toString(),
).format(value);

/// AppBar chuẩn màn phụ huynh: nút back + tiêu đề + tên con.
PreferredSizeWidget parentReportAppBar(
  BuildContext context, {
  required String title,
  String? childName,
  List<Widget>? actions,
}) {
  final cs = Theme.of(context).colorScheme;
  final tt = Theme.of(context).textTheme;
  final bg = parentReportSurface(context);
  return AppBar(
    backgroundColor: bg,
    elevation: 0,
    scrolledUnderElevation: 0.5,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
      color: cs.slate800,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () => Navigator.of(context).maybePop(),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tt.titleMedium?.copyWith(
            color: cs.slate900,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (childName != null && childName.isNotEmpty)
          Text(
            childName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tt.bodySmall?.copyWith(color: cs.slate500),
          ),
      ],
    ),
    actions: actions,
  );
}

/// Chọn kỳ 7 ngày / 4 tuần (đúng 2 giá trị API hỗ trợ).
class ReportPeriodSelector extends StatelessWidget {
  const ReportPeriodSelector({
    super.key,
    required this.period,
    required this.onChanged,
  });

  final ChildReportPeriod period;
  final ValueChanged<ChildReportPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      label: l10n.parentP3PeriodLabel,
      container: true,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (value, label) in [
            (ChildReportPeriod.week, l10n.parentInsightsPeriodWeek),
            (ChildReportPeriod.month, l10n.parentInsightsPeriodMonth),
          ])
            ChoiceChip(
              label: Text(label),
              selected: period == value,
              onSelected: (_) => onChanged(value),
            ),
        ],
      ),
    );
  }
}

/// Khung thẻ trắng bo góc như các thẻ phụ huynh.
class ReportCard extends StatelessWidget {
  const ReportCard({super.key, this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: parentReportCardColor(context),
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: cs.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Semantics(
              header: true,
              child: Text(
                title!,
                style: tt.titleMedium?.copyWith(
                  color: cs.slate900,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

/// Trạng thái rỗng/không khả dụng: icon + tiêu đề + mô tả.
class ReportEmptyState extends StatelessWidget {
  const ReportEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return ReportCard(
      child: Column(
        children: [
          Icon(icon, size: 40, color: cs.slate400),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: tt.titleMedium?.copyWith(
              color: cs.slate900,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: tt.bodyMedium?.copyWith(color: cs.slate500, height: 1.4),
            ),
          ],
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(AppLocalizations.of(context)!.tryAgainButton),
            ),
          ],
        ],
      ),
    );
  }
}

/// Lỗi tải: icon đỏ + câu l10n + nút thử lại.
class ReportErrorState extends StatelessWidget {
  const ReportErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return ReportCard(
      child: Column(
        children: [
          Icon(Icons.error_outline_rounded, size: 40, color: cs.error),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: cs.slate700, height: 1.4),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(AppLocalizations.of(context)!.tryAgainButton),
          ),
        ],
      ),
    );
  }
}

/// Refresh lỗi nhưng còn dữ liệu cũ: báo + nút thử lại.
class ReportStaleBanner extends StatelessWidget {
  const ReportStaleBanner({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: AppRadius.borderMd,
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: cs.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: tt.bodyMedium?.copyWith(color: cs.onErrorContainer),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(AppLocalizations.of(context)!.tryAgainButton),
          ),
        ],
      ),
    );
  }
}
