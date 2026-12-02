import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Tiêu đề mục portfolio; chế độ sửa có nút mắt ẩn/hiện mục.
class PortfolioSectionHeader extends StatelessWidget {
  const PortfolioSectionHeader({
    super.key,
    required this.title,
    required this.visible,
    required this.isEditMode,
    required this.onToggleVisibility,
  });

  final String title;
  final bool visible;
  final bool isEditMode;
  final VoidCallback onToggleVisibility;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        isEditMode ? AppSpacing.xs : AppSpacing.lg,
        isEditMode ? 0 : AppSpacing.xs,
      ),
      child: Row(
        children: [
          // Expanded để title ellipsis khi màn hẹp
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: tt.titleMedium?.copyWith(
                color: visible ? cs.onSurface : cs.onSurfaceVariant,
              ),
            ),
          ),
          if (isEditMode)
            IconButton(
              onPressed: onToggleVisibility,
              tooltip: visible
                  ? l10n.studentPortfolioHideSection(title)
                  : l10n.studentPortfolioShowSection(title),
              icon: Icon(
                visible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: cs.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// Nút chữ "+ Thêm …" cuối mục ở chế độ sửa.
class PortfolioAddButton extends StatelessWidget {
  const PortfolioAddButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: onPressed,
          icon: const Icon(Icons.add_rounded, size: AppIconSize.md),
          label: Text(label),
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        ),
      ),
    );
  }
}
