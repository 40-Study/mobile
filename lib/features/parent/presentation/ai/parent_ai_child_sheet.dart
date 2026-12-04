import 'package:flutter/material.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Sheet "Hỏi về con nào?"; trả id con đã chọn, null khi đóng.
Future<String?> showParentAiChildSheet(
  BuildContext context, {
  required List<FamilyScopeChild> children,
  required String selectedId,
}) => showModalBottomSheet<String>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => _ChildSheet(children: children, selectedId: selectedId),
);

class _ChildSheet extends StatefulWidget {
  const _ChildSheet({required this.children, required this.selectedId});

  final List<FamilyScopeChild> children;
  final String selectedId;

  @override
  State<_ChildSheet> createState() => _ChildSheetState();
}

class _ChildSheetState extends State<_ChildSheet> {
  late String _selected = widget.selectedId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.parentAiPickChildTitle,
                    style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  AppSpacing.vGap4,
                  Text(
                    l10n.parentAiPickChildSubtitle,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            AppSpacing.vGap8,
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final child in widget.children)
                    _ChildRow(
                      child: child,
                      selected: child.id == _selected,
                      onTap: () => setState(() => _selected = child.id),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              child: AppButton(
                key: const Key('parent_ai_child_confirm'),
                label: l10n.parentAiPickChildConfirm,
                onPressed: () => Navigator.of(context).pop(_selected),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dòng phẳng: chấm chọn · tên · lớp.
class _ChildRow extends StatelessWidget {
  const _ChildRow({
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
    final className = child.className;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: AppListRow(
        key: Key('parent_ai_child_${child.id}'),
        leading: Icon(
          selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_unchecked_rounded,
          color: selected ? cs.primary : cs.onSurfaceVariant,
        ),
        title: child.name,
        subtitle: className == null || className.trim().isEmpty
            ? null
            : className,
        showChevron: false,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        onTap: onTap,
      ),
    );
  }
}
