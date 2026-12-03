import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Route chưa có/tạm tắt (404/501/503) → hiện "chưa có", không báo lỗi đỏ.
bool isParentReportUnavailable(Failure? failure) =>
    failure is ServerFailure &&
    const {404, 501, 503}.contains(failure.statusCode);

/// Map [Failure] của `/focus`, `/ai-report`, `/insights` sang câu l10n.
String parentReportFailureText(AppLocalizations l10n, Failure failure) {
  return switch (failure) {
    NetworkFailure() => l10n.parentNetworkErrorRetry,
    UnauthorizedFailure() => l10n.parentSessionExpired,
    ServerFailure(code: 'ERR_CHILD_NOT_LINKED') => l10n.parentApiNotLinked,
    ServerFailure(statusCode: 403) => l10n.parentApiForbidden,
    ServerFailure(statusCode: 429) => l10n.parentP3RateLimited,
    _ when isParentReportUnavailable(failure) => l10n.parentP3Unavailable,
    _ => l10n.parentApiLoadFailed,
  };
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

/// Mức tốt / cần chú ý / kém → màu chữ (không tô nền).
enum InsightTone { good, warn, bad, neutral }

Color insightToneColor(BuildContext context, InsightTone tone) {
  final cs = Theme.of(context).colorScheme;
  return switch (tone) {
    InsightTone.good => context.tokens.success,
    InsightTone.warn => context.tokens.warningText,
    InsightTone.bad => cs.error,
    InsightTone.neutral => cs.onSurface,
  };
}

/// Thang 0–100: ≥80 tốt, ≥50 trung bình, còn lại kém.
InsightTone insightToneOf100(double? v) => switch (v) {
  null => InsightTone.neutral,
  >= 80 => InsightTone.good,
  >= 50 => InsightTone.warn,
  _ => InsightTone.bad,
};

/// Đổi mức [InsightTone] sang [ParentTone] của dòng/khối v7.
ParentTone parentToneOfInsight(InsightTone tone) => switch (tone) {
  InsightTone.good => ParentTone.success,
  InsightTone.warn => ParentTone.warning,
  InsightTone.bad => ParentTone.danger,
  InsightTone.neutral => ParentTone.neutral,
};

/// Mục v7: tiêu đề 17 ([ParentSectionHeader]) + thân, lề ngang 18.
/// [flush] = thân tự lo lề ngang (vd các dòng trạng thái).
class InsightSection extends StatelessWidget {
  const InsightSection({
    super.key,
    required this.title,
    required this.child,
    this.flush = false,
  });

  final String title;
  final Widget child;
  final bool flush;

  @override
  Widget build(BuildContext context) {
    const gutter = EdgeInsets.symmetric(horizontal: kParentSectionHPadding);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ParentSectionHeader(title),
        if (flush) child else Padding(padding: gutter, child: child),
      ],
    );
  }
}

/// Giá trị bên phải dòng, chỉ tô màu chữ.
class InsightValueText extends StatelessWidget {
  const InsightValueText(
    this.text, {
    super.key,
    this.tone = InsightTone.neutral,
  });

  final String text;
  final InsightTone tone;

  @override
  Widget build(BuildContext context) {
    // Giới hạn bề ngang để chữ dài ("Không có điểm") xuống dòng, không tràn
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.4,
      ),
      child: Text(
        text,
        textAlign: TextAlign.end,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: insightToneColor(context, tone),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Chọn kỳ 7 ngày / 4 tuần (đúng 2 giá trị API hỗ trợ).
class InsightPeriodSelector extends StatelessWidget {
  const InsightPeriodSelector({
    super.key,
    required this.period,
    required this.onChanged,
  });

  final ChildReportPeriod period;
  final ValueChanged<ChildReportPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: Semantics(
        label: l10n.parentP3PeriodLabel,
        container: true,
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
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
      ),
    );
  }
}

/// Refresh lỗi nhưng còn dữ liệu cũ: một dòng chữ đỏ + nút thử lại.
class InsightStaleNote extends StatelessWidget {
  const InsightStaleNote({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, 0, 0),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, size: 18, color: cs.error),
          AppSpacing.hGap8,
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.error),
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

/// Khung cuộn chung cho mỗi tab: kéo để làm mới, trạng thái full-height.
class InsightTabScroll extends StatelessWidget {
  const InsightTabScroll({
    super.key,
    required this.onRefresh,
    required this.children,
  });

  final Future<void> Function() onRefresh;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: children,
      ),
    );
  }
}

/// Trạng thái trống/lỗi/đang tải đặt trong ListView của tab.
class InsightStateBox extends StatelessWidget {
  const InsightStateBox.loading({super.key, this.message})
    : icon = null,
      title = null,
      onRetry = null,
      isError = false;

  const InsightStateBox.empty({
    super.key,
    required IconData this.icon,
    required String this.title,
    this.message,
    this.onRetry,
  }) : isError = false;

  const InsightStateBox.error({
    super.key,
    required String this.title,
    this.message,
    required VoidCallback this.onRetry,
  }) : icon = Icons.error_outline_rounded,
       isError = true;

  final IconData? icon;
  final String? title;
  final String? message;
  final VoidCallback? onRetry;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (icon == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            const Center(child: CircularProgressIndicator()),
            if (message != null) ...[
              AppSpacing.vGap12,
              Text(message!, textAlign: TextAlign.center),
            ],
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: AppStateView(
        icon: icon!,
        title: title!,
        message: message,
        isError: isError,
        actionLabel: onRetry == null ? null : l10n.tryAgainButton,
        onAction: onRetry,
      ),
    );
  }
}
