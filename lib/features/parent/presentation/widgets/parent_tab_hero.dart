import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/presentation/widgets/parent_top_bar.dart';
import 'package:study/theme/theme.dart';

/// Padding dưới vùng đầu teal theo mẫu (.B .hero padding-bottom).
const double kParentHeroBottomPadding = 44;

/// Phần tấm trắng đè lên vùng đầu (.B .sheet margin-top -30).
const double kParentSheetOverlap = 30;

/// Một số lớn trong hàng số của vùng đầu / khối tóm tắt.
///
/// [value] null hoặc rỗng → "—". [onTap] mở màn liên quan.
@immutable
class ParentHeroStat {
  const ParentHeroStat({
    required this.value,
    required this.label,
    this.tone = ParentTone.neutral,
    this.onTap,
    this.key,
  });

  final String? value;
  final String label;

  /// danger/warning tô số đỏ nhạt/cam nhạt trên teal; còn lại trắng.
  final ParentTone tone;
  final VoidCallback? onTap;

  /// Key gắn cho ô số (để test chạm).
  final Key? key;

  String get displayValue {
    final v = value?.trim();
    return v == null || v.isEmpty ? '—' : v;
  }
}

/// Khối tóm tắt và vùng đầu dùng cùng kiểu số.
typedef ParentSummaryStat = ParentHeroStat;

/// Cấu hình thanh trên mà `ParentShell` cấp cho từng tab.
///
/// [ParentTabHero] không truyền `topBar` sẽ lấy ở đây (tiêu đề, eyebrow,
/// chip con, tìm kiếm, chuông giống thanh của shell). Khi tab dựng
/// `ParentTabScaffold`, shell nhận [onHeroAttached] và thôi vẽ thanh riêng.
class ParentTabHeroScope extends InheritedWidget {
  const ParentTabHeroScope({
    super.key,
    required this.topBar,
    required this.onHeroAttached,
    required super.child,
  });

  final ParentTopBar topBar;

  /// Gọi sau frame: true khi tab gắn vùng đầu, false khi gỡ. Phải giữ cố
  /// định giữa các lần build (không tạo closure mới).
  final ValueChanged<bool> onHeroAttached;

  static ParentTabHeroScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ParentTabHeroScope>();

  @override
  bool updateShouldNotify(ParentTabHeroScope oldWidget) =>
      topBar != oldWidget.topBar;
}

/// Vùng đầu teal phẳng của tab chính (v7 phong cách B).
///
/// Thanh trên biến thể hero + [stats] (tối đa 3 số, lưới 3 cột padding
/// 2/16/0, số Nunito 900 30, nhãn 11.5/700) hoặc [child] tuỳ biến (Tài
/// khoản: avatar + tên). Status bar sáng. Luôn đi cùng `ParentTabSheet` ngay
/// dưới: vùng đầu chỉ chừa 44 − 30 = 14 dp, 30 dp còn lại do tấm đè lên.
/// ```dart
/// ParentTabHero(stats: [
///   ParentHeroStat(value: '92%', label: l10n.x, onTap: openAttendance),
///   ParentHeroStat(value: '1', label: l10n.y, tone: ParentTone.danger),
/// ])
/// ```
class ParentTabHero extends StatelessWidget {
  const ParentTabHero({
    super.key,
    this.topBar,
    this.stats = const [],
    this.child,
  });

  /// null → lấy từ [ParentTabHeroScope] (shell cấp). Tự đổi sang biến thể
  /// hero.
  final ParentTopBar? topBar;
  final List<ParentHeroStat> stats;

  /// Thay hàng số (vd Tài khoản). Có [child] thì bỏ qua [stats].
  final Widget? child;

  /// Chiều cao cảnh mùa dưới status bar (giống `StudentTabHeader`).
  static const double _sceneExtent = 206;

  @override
  Widget build(BuildContext context) {
    final colors = ParentHeroColors.of(context);
    final decor = ParentSeasonScope.maybeOf(context);
    final bar = topBar ?? ParentTabHeroScope.maybeOf(context)?.topBar;
    final body = child ?? (stats.isEmpty ? null : _StatsRow(stats: stats));
    final topInset = MediaQuery.paddingOf(context).top;
    final content = DefaultTextStyle.merge(
      style: TextStyle(color: colors.foreground),
      child: IconTheme.merge(
        data: IconThemeData(color: colors.foreground),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (bar != null) bar.asHero() else SizedBox(height: topInset),
            ?body,
            const SizedBox(
              height: kParentHeroBottomPadding - kParentSheetOverlap,
            ),
          ],
        ),
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Teal: status bar sáng như cũ; cảnh mùa: theo nền trời
      value:
          decor != null &&
              ThemeData.estimateBrightnessForColor(colors.background) ==
                  Brightness.light
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: decor == null
          ? ColoredBox(
              key: const Key('parent_tab_hero'),
              color: colors.background,
              child: content,
            )
          : SeasonScene(
              key: const Key('parent_tab_hero'),
              decor: decor,
              child: ConstrainedBox(
                // Chừa chỗ cho mặt đất và Owly dưới hàng số
                constraints: BoxConstraints(minHeight: topInset + _sceneExtent),
                child: content,
              ),
            ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final List<ParentHeroStat> stats;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lưới 3 cột cố định: ít số hơn thì để trống cột cuối
          for (var i = 0; i < 3; i++)
            Expanded(
              child: i < stats.length
                  ? _HeroStatCell(stat: stats[i])
                  : const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}

class _HeroStatCell extends StatelessWidget {
  const _HeroStatCell({required this.stat});

  final ParentHeroStat stat;

  @override
  Widget build(BuildContext context) {
    final colors = ParentHeroColors.of(context);
    final tt = Theme.of(context).textTheme;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Số dài/chữ to → thu nhỏ trong cột thay vì tràn
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            stat.displayValue,
            maxLines: 1,
            style: tt.headlineMedium?.copyWith(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              height: 1,
              color: colors.valueColor(stat.tone),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          stat.label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: tt.labelSmall?.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: colors.label,
          ),
        ),
      ],
    );
    return MergeSemantics(
      child: Semantics(
        button: stat.onTap != null,
        child: InkWell(
          key: stat.key,
          onTap: stat.onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: content,
          ),
        ),
      ),
    );
  }
}
