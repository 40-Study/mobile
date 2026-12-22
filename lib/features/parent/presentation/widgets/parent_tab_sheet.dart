import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/theme/theme.dart';

/// Bo góc trên của tấm trắng (.B .sheet).
const double kParentSheetRadius = 22;

/// Padding trên trong tấm (.B .sheet padding-top).
const double kParentSheetTopPadding = 6;

const _sheetRadius = BorderRadius.vertical(
  top: Radius.circular(kParentSheetRadius),
);

/// Tấm trắng bo trên 22 đè 30 dp lên `ParentTabHero` (padding trên 6).
///
/// Đặt ngay dưới hero. Hero chỉ chừa 14 dp dưới; góc bo của tấm có nền teal
/// phía sau nên nhìn như tấm đè −30 (không cần margin âm).
/// - `ParentTabSheet(child: ...)`: widget box.
/// - `ParentTabSheet.sliver(slivers: [...])`: dùng trong `CustomScrollView`.
class ParentTabSheet extends StatelessWidget {
  const ParentTabSheet({super.key, required Widget this.child})
    : slivers = null;

  const ParentTabSheet.sliver({super.key, required List<Widget> this.slivers})
    : child = null;

  final Widget? child;
  final List<Widget>? slivers;

  @override
  Widget build(BuildContext context) {
    final behind = BoxDecoration(
      color: ParentHeroColors.of(context).sheetBackdrop,
    );
    final sheet = BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: _sheetRadius,
    );
    final slivers = this.slivers;
    if (slivers != null) {
      return DecoratedSliver(
        decoration: behind,
        sliver: DecoratedSliver(
          key: const Key('parent_tab_sheet'),
          decoration: sheet,
          sliver: SliverPadding(
            padding: const EdgeInsets.only(top: kParentSheetTopPadding),
            sliver: SliverMainAxisGroup(slivers: slivers),
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: behind,
      child: DecoratedBox(
        key: const Key('parent_tab_sheet'),
        decoration: sheet,
        child: Padding(
          padding: const EdgeInsets.only(top: kParentSheetTopPadding),
          child: child,
        ),
      ),
    );
  }
}

/// Khung tab chính v7: [hero] + tấm trắng cuộn chung một
/// `CustomScrollView`, kéo làm mới khi có [onRefresh].
///
/// Nội dung tấm: [sheetChildren] (box, xếp dọc) hoặc [slivers]. Trong
/// `ParentShell`, dựng khung này là shell tự ẩn thanh trên riêng
/// (qua [ParentTabHeroScope]) và hero vẽ thanh trên biến thể teal.
/// ```dart
/// ParentTabScaffold(
///   hero: ParentTabHero(stats: [...]),
///   onRefresh: () async => bloc.add(const XRefreshed()),
///   sheetChildren: [nextSession, ParentSectionHeader(l10n.todo), ...rows],
/// )
/// ```
class ParentTabScaffold extends StatefulWidget {
  const ParentTabScaffold({
    super.key,
    required this.hero,
    this.sheetChildren,
    this.slivers,
    this.onRefresh,
    this.controller,
    this.bottomPadding = 24,
    this.showSeasonScene = false,
  }) : assert(
         (sheetChildren == null) != (slivers == null),
         'Truyền đúng một trong sheetChildren / slivers',
       );

  final Widget hero;
  final List<Widget>? sheetChildren;
  final List<Widget>? slivers;
  final RefreshCallback? onRefresh;
  final ScrollController? controller;

  /// Khoảng trống cuối tấm.
  final double bottomPadding;

  /// Hero vẽ cảnh chủ đề mùa + Owly (chỉ Trang chủ); classic bỏ qua.
  final bool showSeasonScene;

  @override
  State<ParentTabScaffold> createState() => _ParentTabScaffoldState();
}

class _ParentTabScaffoldState extends State<ParentTabScaffold> {
  ParentTabHeroScope? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = ParentTabHeroScope.maybeOf(context);
    // Callback ổn định (shell giữ cố định) → chỉ báo khi đổi scope thật
    if (scope?.onHeroAttached == _scope?.onHeroAttached) {
      _scope = scope;
      return;
    }
    _notify(_scope, false);
    _scope = scope;
    _notify(scope, true);
  }

  @override
  void dispose() {
    _notify(_scope, false);
    super.dispose();
  }

  // Báo shell sau frame, tránh setState trong lúc build/unmount
  static void _notify(ParentTabHeroScope? scope, bool attached) {
    if (scope == null) return;
    final callback = scope.onHeroAttached;
    SchedulerBinding.instance.addPostFrameCallback((_) => callback(attached));
  }

  @override
  Widget build(BuildContext context) {
    final decor = context.seasonDecor;
    if (!widget.showSeasonScene || decor == null || !decor.hasScene) {
      return _build(context);
    }
    // Hero, tấm và dải status bar đọc màu trời qua scope
    return ParentSeasonScope(
      decor: decor,
      child: Builder(builder: _build),
    );
  }

  Widget _build(BuildContext context) {
    final children = widget.sheetChildren;
    final scroll = CustomScrollView(
      key: const Key('parent_tab_scroll'),
      controller: widget.controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: widget.hero),
        ParentTabSheet.sliver(
          slivers: [
            if (children != null)
              SliverList.list(children: children)
            else
              ...widget.slivers!,
            SliverToBoxAdapter(child: SizedBox(height: widget.bottomPadding)),
          ],
        ),
      ],
    );
    final onRefresh = widget.onRefresh;
    final topInset = MediaQuery.paddingOf(context).top;
    // Nền surface: phần dưới tấm khi nội dung ngắn vẫn trắng
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Stack(
        children: [
          if (onRefresh == null)
            scroll
          else
            RefreshIndicator(
              onRefresh: onRefresh,
              edgeOffset: topInset,
              child: scroll,
            ),
          // Dải teal ghim dưới status bar: nội dung cuộn không chui dưới notch
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: topInset,
            child: ColoredBox(color: ParentHeroColors.of(context).background),
          ),
        ],
      ),
    );
  }
}
