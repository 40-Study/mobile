import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/presentation/children/add_child_screen.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Màn chỉ xem một con: một dòng mảnh (padding 8×18) chứa [ParentChildChip],
/// viền dưới 1dp. Chỉ có ≤1 con / không có scope → ẩn hẳn (cao 0).
///
/// Dính dưới AppBar:
/// ```dart
/// AppBar(title: Text(title), bottom: const ParentChildBar())
/// // load theo con:
/// BlocListener<ParentChildScopeCubit, ParentChildScopeState>(
///   listenWhen: (a, b) => a.singleChildId != b.singleChildId,
///   listener: (context, s) => cubit.load(s.singleChildId!),
/// )
/// ```
/// Màn push từ shell phải mở bằng [parentScopedRoute]: route đó cho biết số
/// con để [preferredSize] = 0 khi ẩn (preferredSize không có context).
class ParentChildBar extends StatelessWidget implements PreferredSizeWidget {
  const ParentChildBar({super.key, this.showLinkChild = false});

  /// Có "Liên kết thêm con" cuối sheet.
  final bool showLinkChild;

  // 8 + chip 22 + 8; chip chữ lớn vẫn vừa nhờ clamp text scale
  static const double _rowHeight = 38;

  // Scope của route phụ huynh gần nhất, set trong [parentScopedRoute]
  static ParentChildScopeCubit? _routeScope;

  static bool get _visible => (_routeScope?.state.children.length ?? 0) > 1;

  @override
  Size get preferredSize => Size.fromHeight(_visible ? _rowHeight + 1 : 0);

  @override
  Widget build(BuildContext context) {
    final height = preferredSize.height;
    if (height == 0) return const SizedBox.shrink();
    return SizedBox(
      height: height,
      child: Column(
        children: [
          SizedBox(
            height: _rowHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: ParentChildChip(showLinkChild: showLinkChild),
                ),
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1),
        ],
      ),
    );
  }
}

/// Chip "Minh Anh ▾" (pill nền primaryContainer); chạm mở sheet chọn con.
///
/// Đọc [ParentChildScopeCubit] trên cây; không có cubit hoặc ≤1 con → ẩn.
/// Dùng cạnh tiêu đề `ParentTopBar` và trong [ParentChildBar].
class ParentChildChip extends StatelessWidget {
  const ParentChildChip({
    super.key,
    this.allowAllChildren = false,
    this.showLinkChild = false,
    this.onHero = false,
  });

  /// Có "Cả N con" (chỉ Trang chủ).
  final bool allowAllChildren;

  /// Có "Liên kết thêm con" cuối sheet (tab chính).
  final bool showLinkChild;

  /// Trên vùng đầu teal ([ParentHeroColors]): nền trắng 18%, chữ trắng.
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ParentChildScopeCubit?>();
    if (cubit == null) return const SizedBox.shrink();
    return BlocBuilder<ParentChildScopeCubit, ParentChildScopeState>(
      bloc: cubit,
      builder: (context, state) {
        if (state.children.length < 2) return const SizedBox.shrink();
        final l10n = AppLocalizations.of(context)!;
        final cs = Theme.of(context).colorScheme;
        final tt = Theme.of(context).textTheme;
        final hero = onHero ? ParentHeroColors.of(context) : null;
        final fill = hero?.chipFill ?? cs.primaryContainer;
        final ink = hero?.foreground ?? cs.onPrimaryContainer;
        final showAll = allowAllChildren && state.isAllChildren;
        final label = showAll
            ? l10n.parentChildAll(state.children.length)
            : parentChildShortName(state.singleChild!.name);
        return Semantics(
          button: true,
          hint: l10n.parentChildBarHint,
          child: Material(
            color: fill,
            shape: const StadiumBorder(),
            child: InkWell(
              key: const Key('parent_child_bar'),
              customBorder: const StadiumBorder(),
              onTap: () => showParentChildPicker(
                context,
                allowAllChildren: allowAllChildren,
                showLinkChild: showLinkChild,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(10, 3, 6, 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.labelMedium?.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    AppSpacing.hGap4,
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: AppIconSize.sm,
                      color: ink,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Tên gọn cho chip: "Trần Minh Anh" → "Minh Anh" (≥3 chữ lấy 2 chữ cuối).
String parentChildShortName(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  return parts.length >= 3 ? parts.sublist(parts.length - 2).join(' ') : name;
}

class _ChildAvatar extends StatelessWidget {
  const _ChildAvatar({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: AppIconSize.lg / 2,
      backgroundColor: cs.primaryContainer,
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: cs.onPrimaryContainer,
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
        ).push(parentScopedRoute<void>(context, (_) => const AddChildScreen()));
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

/// Route màn phụ huynh: mang [ParentChildScopeCubit] của shell + [ParentTheme]
/// (teal); màn đích đọc `context.read<ParentChildScopeCubit>()` và dùng được
/// [ParentChildBar].
Route<T> parentScopedRoute<T>(BuildContext context, WidgetBuilder builder) {
  final cubit = context.read<ParentChildScopeCubit?>();
  ParentChildBar._routeScope = cubit;
  return MaterialPageRoute<T>(
    builder: (routeContext) => ParentTheme(
      child: cubit == null
          ? Builder(builder: builder)
          : BlocProvider.value(
              value: cubit,
              child: Builder(builder: builder),
            ),
    ),
  );
}

/// Con đang xem cho màn một con; null khi không có scope hoặc chưa có con.
FamilyScopeChild? parentSingleChildOf(BuildContext context) =>
    context.read<ParentChildScopeCubit?>()?.state.singleChild;
