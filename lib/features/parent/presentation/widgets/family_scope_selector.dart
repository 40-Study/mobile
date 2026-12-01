import 'package:flutter/material.dart';

import 'package:study/features/parent/data/models/models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Thanh chọn phạm vi con dùng chung cho toàn bộ role Parent:
/// "Tất cả các con" + từng con.
/// Khi chưa liên kết con hiển thị nút liên kết.
class FamilyScopeSelector extends StatelessWidget {
  const FamilyScopeSelector({
    super.key,
    required this.children,
    required this.selectedChildId,
    required this.onSelected,
    this.onLinkChild,
    this.showAllOption = true,
    this.compactEmpty = false,
  });

  final List<FamilyScopeChild> children;
  final String? selectedChildId;
  final ValueChanged<String?> onSelected;
  final VoidCallback? onLinkChild;
  final bool showAllOption;
  final bool compactEmpty;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      if (compactEmpty) return _buildCompactEmptyState(context);
      return _buildEmptyState(context);
    }

    final showAllChip = showAllOption && children.length > 1;

    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        scrollDirection: Axis.horizontal,
        itemCount: showAllChip ? children.length + 1 : children.length,
        separatorBuilder: (_, _) => AppSpacing.hGap8,
        itemBuilder: (context, index) {
          if (showAllChip && index == 0) {
            return _AllChildrenChip(
              count: children.length,
              selected: selectedChildId == null,
              onTap: () => onSelected(null),
            );
          }
          final child = showAllChip ? children[index - 1] : children[index];
          final isSelected = selectedChildId != null
              ? selectedChildId == child.id
              : (!showAllOption && index == 0);
          return _ChildChip(
            child: child,
            selected: isSelected,
            onTap: () => onSelected(child.id),
          );
        },
      ),
    );
  }

  Widget _buildCompactEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return SizedBox(
      height: 44,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Row(
          children: [
            Icon(Icons.family_restroom_outlined, size: 20, color: cs.slate500),
            AppSpacing.hGap8,
            Expanded(
              child: Text(
                l10n.parentScopeNotLinked,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tt.bodySmall?.copyWith(color: cs.slate600),
              ),
            ),
            TextButton.icon(
              onPressed: onLinkChild,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.parentScopeLinkAction),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: AppRadius.borderLg,
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            Icon(Icons.family_restroom_outlined, size: 32, color: cs.slate400),
            AppSpacing.vGap8,
            Text(
              l10n.parentScopeEmptyTitle,
              style: tt.titleSmall?.copyWith(
                color: cs.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
            AppSpacing.vGap4,
            Text(
              l10n.parentScopeEmptyBody,
              style: tt.bodySmall?.copyWith(color: cs.slate500),
              textAlign: TextAlign.center,
            ),
            AppSpacing.vGap12,
            OutlinedButton.icon(
              onPressed: onLinkChild,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.parentScopeLinkChildAccount),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllChildrenChip extends StatelessWidget {
  const _AllChildrenChip({
    required this.selected,
    required this.count,
    required this.onTap,
  });

  final bool selected;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: selected ? cs.blue600 : Colors.white,
          borderRadius: AppRadius.borderFull,
          border: selected
              ? null
              : Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
          boxShadow: [
            BoxShadow(
              color: cs.shadow.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.groups_rounded,
              color: selected ? Colors.white : cs.slate600,
              size: 20,
            ),
            AppSpacing.hGap8,
            Text(
              l10n.parentScopeAllChildren,
              style: tt.labelLarge?.copyWith(
                color: selected ? Colors.white : cs.slate700,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withValues(alpha: 0.25)
                    : cs.slate100,
                borderRadius: AppRadius.borderFull,
              ),
              child: Text(
                '$count',
                style: tt.labelSmall?.copyWith(
                  color: selected ? Colors.white : cs.slate700,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChildChip extends StatelessWidget {
  const _ChildChip({
    required this.child,
    required this.selected,
    required this.onTap,
  });

  final FamilyScopeChild child;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: AppRadius.borderFull,
          border: selected
              ? Border.all(color: cs.blue600, width: 1.5)
              : Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
          boxShadow: [
            BoxShadow(
              color: cs.shadow.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: child.badgeColor,
              child: Text(
                child.initialLetter,
                style: tt.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                ),
              ),
            ),
            AppSpacing.hGap8,
            Text(
              child.className != null
                  ? '${child.name} (${child.className})'
                  : child.name,
              style: tt.labelLarge?.copyWith(
                color: selected ? cs.blue700 : cs.slate800,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
