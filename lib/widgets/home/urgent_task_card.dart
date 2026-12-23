import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Mức gấp của việc đứng đầu thẻ [UrgentTaskCard].
enum UrgentTaskTone { danger, warning, neutral }

/// Thẻ "Cần xử lý" kiểu một-việc-gấp-nhất (dùng ở trang chủ cả 3 vai trò).
///
/// Đầu thẻ: nhãn mức gấp + tiêu đề + mô tả + nút hành động.
/// Chân thẻ (tuỳ chọn): một dòng tóm tắt các việc còn lại, chạm để xem hết.
class UrgentTaskCard extends StatelessWidget {
  const UrgentTaskCard({
    super.key,
    required this.label,
    required this.title,
    this.subtitle,
    this.tone = UrgentTaskTone.danger,
    this.actionLabel,
    this.onAction,
    this.restSummary,
    this.onRestTap,
  });

  /// Nhãn nhỏ phía trên, ví dụ "LÀM TRƯỚC · QUÁ HẠN".
  final String label;
  final String title;
  final String? subtitle;
  final UrgentTaskTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Dòng tóm tắt các việc còn lại, ví dụ "Còn 3 việc: …". Null thì ẩn.
  final String? restSummary;
  final VoidCallback? onRestTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final palette = context.learningPalette;
    final labelColor = switch (tone) {
      UrgentTaskTone.danger => palette.dangerText,
      UrgentTaskTone.warning => palette.warningText,
      UrgentTaskTone.neutral => cs.onSurfaceVariant,
    };

    return Material(
      color: cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: cs.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: tt.labelSmall?.copyWith(
                          color: labelColor,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (actionLabel != null) ...[
                  const SizedBox(width: AppSpacing.md),
                  FilledButton(
                    key: const Key('urgent_task_action'),
                    onPressed: onAction,
                    style: FilledButton.styleFrom(
                      backgroundColor: cs.onSurface,
                      foregroundColor: cs.surface,
                      minimumSize: const Size(64, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(actionLabel!),
                  ),
                ],
              ],
            ),
          ),
          if (restSummary != null)
            InkWell(
              key: const Key('urgent_task_rest'),
              onTap: onRestTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                color: cs.surfaceContainerLow,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md + 2,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        restSummary!,
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: .8),
                        ),
                      ),
                    ),
                    if (onRestTap != null)
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: cs.onSurfaceVariant,
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
