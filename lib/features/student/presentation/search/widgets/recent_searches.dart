import 'package:flutter/material.dart';
import 'package:study/features/parent/presentation/profile/widgets/settings_section.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Từ khoá tìm gần đây: dòng phẳng có nút xoá từng dòng + "Xóa tất cả".
class RecentSearches extends StatelessWidget {
  const RecentSearches({
    super.key,
    required this.searches,
    required this.onTap,
    required this.onClear,
    this.onRemove,
  });

  final List<String> searches;
  final ValueChanged<String> onTap;
  final VoidCallback onClear;
  final ValueChanged<String>? onRemove;

  @override
  Widget build(BuildContext context) {
    if (searches.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: SettingsGroup(
        title: l10n.studentSearchRecent,
        titleTrailing: TextButton(
          onPressed: onClear,
          child: Text(l10n.studentSearchClearAll),
        ),
        children: [
          for (final s in searches)
            AppListRow(
              title: s,
              onTap: () => onTap(s),
              showChevron: false,
              padding: const EdgeInsets.only(
                left: AppSpacing.lg,
                top: AppSpacing.xs,
                bottom: AppSpacing.xs,
              ),
              leading: AppIconBadge(
                Icons.history_rounded,
                size: 36,
                color: cs.onSurfaceVariant,
                background: cs.surfaceContainerHighest,
              ),
              trailing: onRemove == null
                  ? null
                  : IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).deleteButtonTooltip,
                      onPressed: () => onRemove!(s),
                      icon: Icon(
                        Icons.close_rounded,
                        size: AppIconSize.md,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}
