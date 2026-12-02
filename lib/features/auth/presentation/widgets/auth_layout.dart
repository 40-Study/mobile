import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/role_header_band.dart';

/// Màu nền màn auth: primary ở light, primaryContainer ở dark cho đỡ chói.
({Color bg, Color fg}) authBackdropColors(BuildContext context) {
  final cs = Theme.of(context).colorScheme;
  final dark = cs.brightness == Brightness.dark;
  return dark
      ? (bg: cs.primaryContainer, fg: cs.onPrimaryContainer)
      : (bg: cs.primary, fg: cs.onPrimary);
}

/// AppBar trong suốt trên nền primary của auth.
class AuthAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AuthAppBar({super.key, this.leading, this.title});

  final Widget? leading;
  final Widget? title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final c = authBackdropColors(context);
    return AppBar(
      backgroundColor: c.bg,
      foregroundColor: c.fg,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      toolbarHeight: kToolbarHeight,
      systemOverlayStyle: _overlayStyle,
      leading: leading,
      title: title,
    );
  }
}

// Nền auth luôn đậm nên icon status bar luôn sáng
const _overlayStyle = SystemUiOverlayStyle.light;

/// Body auth: lưới chấm trên nền primary, [header] trên, [sheet] phủ phần dưới.
class AuthBody extends StatelessWidget {
  const AuthBody({
    super.key,
    required this.sheet,
    this.header,
    this.safeTop = true,
  });

  final Widget? header;
  final Widget sheet;

  /// false khi đã có AppBar lo phần status bar.
  final bool safeTop;

  @override
  Widget build(BuildContext context) {
    final c = authBackdropColors(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle,
      child: CustomPaint(
        painter: DotGridPainter(
          background: c.bg,
          dot: c.fg.withValues(alpha: 0.18),
        ),
        child: CustomScrollView(
          slivers: [
            if (header != null)
              SliverSafeArea(
                top: safeTop,
                bottom: false,
                sliver: SliverToBoxAdapter(child: header),
              )
            else if (safeTop)
              SliverToBoxAdapter(
                child: SizedBox(height: MediaQuery.paddingOf(context).top),
              ),
            // Không dùng SliverFillRemaining: nó đo intrinsic height,
            // sai với Wrap/LayoutBuilder => overflow. Kéo sheet tới đáy bằng minHeight.
            SliverLayoutBuilder(
              builder: (context, constraints) => SliverToBoxAdapter(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.remainingPaintExtent,
                  ),
                  child: sheet,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tiêu đề trên nền primary, dùng cho màn không có gấu (đăng ký, OTP).
class AuthHeroTitle extends StatelessWidget {
  const AuthHeroTitle({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = authBackdropColors(context);
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xs,
        AppSpacing.xl,
        AppSpacing.xl + 4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: tt.headlineMedium?.copyWith(color: c.fg)),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle!,
              style: tt.bodyMedium?.copyWith(
                color: c.fg.withValues(alpha: 0.88),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
