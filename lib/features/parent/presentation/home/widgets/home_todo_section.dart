import 'package:flutter/material.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/home/widgets/home_section.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Khối "Cần xử lý": dòng phẳng + chấm trạng thái; ẩn khi không có việc.
class HomeTodoSection extends StatelessWidget {
  const HomeTodoSection({
    super.key,
    required this.alerts,
    required this.status,
    required this.showChildName,
    required this.childNameOf,
    required this.onRetry,
    this.errorMessage,
    this.onAlertTap,
  });

  final List<ParentAlertItem> alerts;
  final HomeSectionStatus status;

  /// "Cả nhà": thêm tên con trước mỗi dòng.
  final bool showChildName;
  final String Function(ParentAlertItem alert) childNameOf;
  final VoidCallback onRetry;
  final String? errorMessage;

  /// Trả null → dòng không bấm được (chưa có màn đích).
  final VoidCallback? Function(ParentAlertItem alert)? onAlertTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final List<Widget> rows;
    switch (status) {
      case HomeSectionStatus.initial:
      case HomeSectionStatus.loading:
        rows = const [HomeSkeletonRow(), HomeSkeletonRow()];
      case HomeSectionStatus.failure:
        rows = [
          HomeInlineError(
            message: errorMessage ?? l10n.parentHomeActionLoadFailed,
            onRetry: onRetry,
          ),
        ];
      case HomeSectionStatus.success:
        // Không việc gì → ẩn hẳn khối
        if (alerts.isEmpty) return const SizedBox.shrink();
        final sorted = List<ParentAlertItem>.of(alerts)
          ..sort((a, b) => a.tier.index.compareTo(b.tier.index));
        rows = [
          for (final alert in sorted)
            _TodoRow(
              alert: alert,
              childName: showChildName ? childNameOf(alert) : null,
              onTap: onAlertTap?.call(alert),
            ),
        ];
    }
    return HomeSection(title: l10n.parentHomeTodoTitle, children: rows);
  }
}

class _TodoRow extends StatelessWidget {
  const _TodoRow({required this.alert, this.childName, this.onTap});

  final ParentAlertItem alert;
  final String? childName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final texts = _alertTexts(l10n, alert);
    final color = switch (alert.tier) {
      ParentAlertTier.emergency => cs.error,
      ParentAlertTier.dueToday => context.tokens.streak,
      ParentAlertTier.nextEvent => cs.primary,
      ParentAlertTier.generalInfo => cs.onSurfaceVariant,
    };
    final title = childName == null || childName!.isEmpty
        ? texts.title
        : '$childName · ${texts.title}';

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  HomeStatusLabel(label: texts.status, color: color),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}

// Alert quá hạn / chưa tải đủ dựng text theo locale; alert khác giữ text sẵn
({String title, String status}) _alertTexts(
  AppLocalizations l10n,
  ParentAlertItem alert,
) {
  final overdue = alert.overdueNotice;
  if (overdue != null) {
    final name = overdue.title?.trim();
    return (
      title: name == null || name.isEmpty
          ? (alert.subjectName.isEmpty
                ? l10n.parentAlertHomework
                : alert.subjectName)
          : name,
      status: l10n.parentHomeworkFilterOverdue,
    );
  }
  final partial = alert.partialNotice;
  if (partial != null) {
    final total = partial.total;
    final scope = total != null && total > partial.loaded
        ? '${partial.loaded}/$total'
        : l10n.parentAlertPartialFirst(partial.loaded);
    return (
      title: l10n.parentAlertPartialDetail(scope),
      status: l10n.parentAlertPartialTag,
    );
  }
  final detail = alert.detail.isEmpty ? alert.subjectName : alert.detail;
  return (
    title: detail,
    status: alert.tagLabel.isEmpty ? alert.metaText : alert.tagLabel,
  );
}
