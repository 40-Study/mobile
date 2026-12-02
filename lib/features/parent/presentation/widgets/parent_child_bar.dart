import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/presentation/children/add_child_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Nền của [ParentChildBar]: dải màu tab chính, hoặc dưới AppBar màn con.
enum ParentChildBarTone { band, surface }

/// Dòng "con đang xem" (avatar · tên · lớp · ▾); chạm mở sheet chọn con.
///
/// Đọc/ghi [ParentChildScopeCubit] trên cây; không có cubit/chưa có con → ẩn.
///
/// Màn chỉ xem một con (Chuyên cần, Bài tập…), dính dưới AppBar:
/// ```dart
/// AppBar(title: Text(title), bottom: const ParentChildBar())
/// // load theo con:
/// BlocListener<ParentChildScopeCubit, ParentChildScopeState>(
///   listenWhen: (a, b) => a.singleChildId != b.singleChildId,
///   listener: (context, s) => cubit.load(s.singleChildId!),
/// )
/// ```
/// Màn push từ shell phải mở bằng [parentScopedRoute] để đọc được cubit.
class ParentChildBar extends StatelessWidget implements PreferredSizeWidget {
  const ParentChildBar({
    super.key,
    this.tone = ParentChildBarTone.surface,
    this.allowAllChildren = false,
    this.showLinkChild = false,
  });

  final ParentChildBarTone tone;

  /// Có dòng "Cả N con" (chỉ Trang chủ).
  final bool allowAllChildren;

  /// Có "Liên kết thêm con" cuối sheet (chỉ tab chính).
  final bool showLinkChild;

  static const double _rowHeight = 48;

  @override
  Size get preferredSize =>
      const Size.fromHeight(_rowHeight + AppSpacing.sm + 1);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ParentChildScopeCubit?>();
    if (cubit == null) return const SizedBox.shrink();
    return BlocBuilder<ParentChildScopeCubit, ParentChildScopeState>(
      bloc: cubit,
      builder: (context, state) {
        if (!state.hasChildren) return const SizedBox.shrink();
        final row = _ChildRow(
          state: state,
          tone: tone,
          allowAllChildren: allowAllChildren,
          onTap: () => showParentChildPicker(
            context,
            allowAllChildren: allowAllChildren,
            showLinkChild: showLinkChild,
          ),
        );
        if (tone == ParentChildBarTone.band) return row;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: row,
            ),
            const Divider(height: 1, thickness: 1),
          ],
        );
      },
    );
  }
}

class _ChildRow extends StatelessWidget {
  const _ChildRow({
    required this.state,
    required this.tone,
    required this.allowAllChildren,
    required this.onTap,
  });

  final ParentChildScopeState state;
  final ParentChildBarTone tone;
  final bool allowAllChildren;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final fg = tone == ParentChildBarTone.band
        ? tokens.onRoleBand(AppRole.parent, cs)
        : cs.onSurface;
    final showAll = allowAllChildren && state.isAllChildren;
    final child = showAll ? null : state.singleChild;
    final name = showAll
        ? l10n.parentChildAll(state.children.length)
        : child!.name;
    final sub = showAll ? null : child!.className;

    return Semantics(
      button: true,
      hint: l10n.parentChildBarHint,
      child: Material(
        color: fg.withValues(alpha: 0.12),
        borderRadius: AppRadius.borderMd,
        child: InkWell(
          key: const Key('parent_child_bar'),
          onTap: onTap,
          borderRadius: AppRadius.borderMd,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: ParentChildBar._rowHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                children: [
                  _ChildAvatar(
                    label: showAll
                        ? '${state.children.length}'
                        : child!.initialLetter,
                  ),
                  AppSpacing.hGap8,
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleSmall?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (sub != null && sub.isNotEmpty) ...[
                    AppSpacing.hGap8,
                    Expanded(
                      child: Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodySmall?.copyWith(
                          color: fg.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ] else
                    const Spacer(),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: fg,
                    size: AppIconSize.md,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChildAvatar extends StatelessWidget {
  const _ChildAvatar({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    return CircleAvatar(
      radius: AppIconSize.lg / 2,
      backgroundColor: cs.surfaceContainerLowest,
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: tokens.roleColor(AppRole.parent, cs),
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

/// Sheet "Đang xem": từng con (+ "Cả N con" nếu [allowAllChildren]);
/// chọn → cập nhật cubit.
Future<void> showParentChildPicker(
  BuildContext context, {
  bool allowAllChildren = false,
  bool showLinkChild = false,
}) {
  final cubit = context.read<ParentChildScopeCubit?>();
  if (cubit == null) return Future.value();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => _ChildPickerSheet(
      state: cubit.state,
      allowAllChildren: allowAllChildren,
      showLinkChild: showLinkChild,
      onSelected: (id) {
        Navigator.pop(sheetContext);
        cubit.childSelected(id);
      },
      onLinkChild: () {
        Navigator.pop(sheetContext);
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const AddChildScreen()));
      },
    ),
  );
}

class _ChildPickerSheet extends StatelessWidget {
  const _ChildPickerSheet({
    required this.state,
    required this.allowAllChildren,
    required this.showLinkChild,
    required this.onSelected,
    required this.onLinkChild,
  });

  final ParentChildScopeState state;
  final bool allowAllChildren;
  final bool showLinkChild;
  final ValueChanged<String?> onSelected;
  final VoidCallback onLinkChild;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final current = allowAllChildren && state.isAllChildren
        ? null
        : state.singleChildId;

    Widget row({
      required Key key,
      required String avatar,
      required String title,
      String? subtitle,
      required bool selected,
      required VoidCallback onTap,
    }) => ListTile(
      key: key,
      contentPadding: EdgeInsets.zero,
      leading: _ChildAvatar(label: avatar),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: subtitle == null || subtitle.isEmpty ? null : Text(subtitle),
      trailing: selected
          ? Icon(
              Icons.check_rounded,
              color: Theme.of(context).colorScheme.primary,
            )
          : null,
      selected: selected,
      onTap: onTap,
    );

    final rows = <Widget>[
      for (final c in state.children)
        row(
          key: Key('parent_child_option_${c.id}'),
          avatar: c.initialLetter,
          title: c.name,
          subtitle: c.className,
          selected: current == c.id,
          onTap: () => onSelected(c.id),
        ),
      if (allowAllChildren && state.children.length > 1)
        row(
          key: const Key('parent_child_option_all'),
          avatar: '${state.children.length}',
          title: l10n.parentChildAll(state.children.length),
          subtitle: l10n.parentChildAllHomeOnly,
          selected: current == null,
          onTap: () => onSelected(null),
        ),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.parentChildPickerTitle,
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            AppSpacing.vGap4,
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              rows[i],
            ],
            if (showLinkChild)
              TextButton.icon(
                key: const Key('parent_child_link_more'),
                onPressed: onLinkChild,
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.parentChildLinkMore),
              ),
          ],
        ),
      ),
    );
  }
}

/// Route mang theo [ParentChildScopeCubit] của shell; màn đích đọc
/// `context.read<ParentChildScopeCubit>()` và dùng được [ParentChildBar].
Route<T> parentScopedRoute<T>(BuildContext context, WidgetBuilder builder) {
  final cubit = context.read<ParentChildScopeCubit?>();
  return MaterialPageRoute<T>(
    builder: (routeContext) => cubit == null
        ? builder(routeContext)
        : BlocProvider.value(
            value: cubit,
            child: Builder(builder: builder),
          ),
  );
}

/// Con đang xem cho màn một con; null khi không có scope hoặc chưa có con.
FamilyScopeChild? parentSingleChildOf(BuildContext context) =>
    context.read<ParentChildScopeCubit?>()?.state.singleChild;
