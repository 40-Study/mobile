import 'package:flutter/material.dart';

import 'theme_variant.dart';

/// Màu cảnh header theo chủ đề mùa (trời, lớp xa/giữa/gần, hạt rơi).
///
/// Gắn vào ThemeData như ThemeExtension; classic không có cảnh
/// ([hasScene] = false) nên header giữ dải màu vai trò như cũ.
@immutable
class SeasonDecor extends ThemeExtension<SeasonDecor> {
  const SeasonDecor({
    required this.variant,
    required this.skyTop,
    required this.skyBottom,
    required this.glow,
    required this.glowAt,
    required this.far,
    required this.farAccent,
    required this.mid,
    required this.midAccent,
    required this.near,
    required this.nearShade,
    required this.particle,
    required this.particleAlt,
    required this.wood,
    required this.foliage,
    required this.onSky,
    required this.onSkyMuted,
    required this.shadowOpacity,
  });

  final AppThemeVariant variant;
  final Color skyTop;
  final Color skyBottom;

  /// Quầng sáng (mặt trời, ánh tuyết) và vị trí trong khung thiết kế 390x256.
  final Color glow;
  final Offset glowAt;

  /// Lớp xa: núi, đồi, biển xa. [farAccent]: chóp tuyết, cây xa.
  final Color far;
  final Color farAccent;

  /// Lớp giữa: rặng thông, đồi xanh, sóng, tán cây.
  final Color mid;
  final Color midAccent;

  /// Mặt đất nơi Owly đứng.
  final Color near;
  final Color nearShade;

  /// Hạt rơi: tuyết, cánh hoa, lá; [particleAlt] là màu phụ (nhị, lá vàng).
  final Color particle;
  final Color particleAlt;

  /// Cành cây, thân cây, thân dừa.
  final Color wood;

  /// Mây, lá dừa.
  final Color foliage;

  /// Chữ/icon trên nền trời.
  final Color onSky;
  final Color onSkyMuted;
  final double shadowOpacity;

  bool get hasScene => variant.isSeasonal;

  /// Nền trời dọc, dùng cho cảnh và thẻ xem trước chủ đề.
  LinearGradient get skyGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [skyTop, skyBottom],
    stops: const [0, 0.8],
  );

  /// Cảnh theo chủ đề; null với classic.
  static SeasonDecor? of(AppThemeVariant variant, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (variant) {
      AppThemeVariant.classic => null,
      AppThemeVariant.winter => dark ? _winterDark : _winterLight,
      AppThemeVariant.spring => dark ? _springDark : _springLight,
      AppThemeVariant.summer => dark ? _summerDark : _summerLight,
      AppThemeVariant.autumn => dark ? _autumnDark : _autumnLight,
    };
  }

  // Bảng màu cố định theo chủ đề; đổi chủ đề thì lấy qua [of]
  @override
  SeasonDecor copyWith() => this;

  @override
  SeasonDecor lerp(ThemeExtension<SeasonDecor>? other, double t) {
    if (other is! SeasonDecor) return this;
    // Cảnh khác chủ đề thì đổi hẳn, chỉ lerp màu khi cùng chủ đề
    if (other.variant != variant) return t < 0.5 ? this : other;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return SeasonDecor(
      variant: variant,
      skyTop: l(skyTop, other.skyTop),
      skyBottom: l(skyBottom, other.skyBottom),
      glow: l(glow, other.glow),
      glowAt: Offset.lerp(glowAt, other.glowAt, t)!,
      far: l(far, other.far),
      farAccent: l(farAccent, other.farAccent),
      mid: l(mid, other.mid),
      midAccent: l(midAccent, other.midAccent),
      near: l(near, other.near),
      nearShade: l(nearShade, other.nearShade),
      particle: l(particle, other.particle),
      particleAlt: l(particleAlt, other.particleAlt),
      wood: l(wood, other.wood),
      foliage: l(foliage, other.foliage),
      onSky: l(onSky, other.onSky),
      onSkyMuted: l(onSkyMuted, other.onSkyMuted),
      shadowOpacity: shadowOpacity + (other.shadowOpacity - shadowOpacity) * t,
    );
  }

  static const _winterLight = SeasonDecor(
    variant: AppThemeVariant.winter,
    skyTop: Color(0xFFBCD4F0),
    skyBottom: Color(0xFFEEF4FB),
    glow: Color(0xD9FFFFFF),
    glowAt: Offset(330, 70),
    far: Color(0xFFA9C1DE),
    farAccent: Color(0xFFF6F9FD),
    mid: Color(0xFF5E82AC),
    midAccent: Color(0xFF8FB4E0),
    near: Color(0xFFFFFFFF),
    nearShade: Color(0xFFD5E3F3),
    particle: Color(0xFFFFFFFF),
    particleAlt: Color(0xFF8FB4E0),
    wood: Color(0xFF5E82AC),
    foliage: Color(0xFFFFFFFF),
    onSky: Color(0xFF1F2633),
    onSkyMuted: Color(0xFF4B5568),
    shadowOpacity: 0.16,
  );

  static const _winterDark = SeasonDecor(
    variant: AppThemeVariant.winter,
    skyTop: Color(0xFF0A1526),
    skyBottom: Color(0xFF1B2F4B),
    glow: Color(0x47AACDF5),
    glowAt: Offset(330, 60),
    far: Color(0xFF2C4769),
    farAccent: Color(0xFF8EA8C7),
    mid: Color(0xFF1A3050),
    midAccent: Color(0xFF4F78A8),
    near: Color(0xFFC9DAEE),
    nearShade: Color(0xFF93ABC6),
    particle: Color(0xFFE6F0FB),
    particleAlt: Color(0xFF4F78A8),
    wood: Color(0xFF1A3050),
    foliage: Color(0xFFE6F0FB),
    onSky: Color(0xFFE4E9F0),
    onSkyMuted: Color(0xFFA9B4C4),
    shadowOpacity: 0.35,
  );

  static const _springLight = SeasonDecor(
    variant: AppThemeVariant.spring,
    skyTop: Color(0xFFF8D2DF),
    skyBottom: Color(0xFFFFF4EA),
    glow: Color(0xF2FFF0CD),
    glowAt: Offset(320, 110),
    far: Color(0xFFEBCAD3),
    farAccent: Color(0xFFEE8AB1),
    mid: Color(0xFFA8CFA2),
    midAccent: Color(0xFFEE8AB1),
    near: Color(0xFF86B97F),
    nearShade: Color(0xFF5F955A),
    particle: Color(0xFFEE8AB1),
    particleAlt: Color(0xFFE3AA22),
    wood: Color(0xFF8A5A44),
    foliage: Color(0xFFEE8AB1),
    onSky: Color(0xFF2A2226),
    onSkyMuted: Color(0xFF62555C),
    shadowOpacity: 0.18,
  );

  static const _springDark = SeasonDecor(
    variant: AppThemeVariant.spring,
    skyTop: Color(0xFF1F1018),
    skyBottom: Color(0xFF3A2230),
    glow: Color(0x33FFB4D2),
    glowAt: Offset(320, 110),
    far: Color(0xFF4A2C3B),
    farAccent: Color(0xFFC45C88),
    mid: Color(0xFF2B4A32),
    midAccent: Color(0xFFC45C88),
    near: Color(0xFF355F3C),
    nearShade: Color(0xFF274A2D),
    particle: Color(0xFFC45C88),
    particleAlt: Color(0xFFC99A2E),
    wood: Color(0xFFA07A66),
    foliage: Color(0xFFC45C88),
    onSky: Color(0xFFEFE6EA),
    onSkyMuted: Color(0xFFC2B3BA),
    shadowOpacity: 0.35,
  );

  static const _summerLight = SeasonDecor(
    variant: AppThemeVariant.summer,
    skyTop: Color(0xFFB4E2F3),
    skyBottom: Color(0xFFEEFAF8),
    glow: Color(0xF2FFE28C),
    glowAt: Offset(232, 50),
    far: Color(0xFF5DB9C6),
    farAccent: Color(0xFF2C96AA),
    mid: Color(0xFF2C96AA),
    midAccent: Color(0xFFFFFFFF),
    near: Color(0xFFF0DCA8),
    nearShade: Color(0xFFD9BE80),
    particle: Color(0xFFF5B82E),
    particleAlt: Color(0xFFFFFFFF),
    wood: Color(0xFF7A5A3A),
    foliage: Color(0xFF2E8B57),
    onSky: Color(0xFF1E2A28),
    onSkyMuted: Color(0xFF45554F),
    shadowOpacity: 0.18,
  );

  static const _summerDark = SeasonDecor(
    variant: AppThemeVariant.summer,
    skyTop: Color(0xFF0A1C29),
    skyBottom: Color(0xFF173A44),
    glow: Color(0x38FFCD78),
    glowAt: Offset(232, 50),
    far: Color(0xFF14535F),
    farAccent: Color(0xFF1B6977),
    mid: Color(0xFF1B6977),
    midAccent: Color(0xFFCFE9EC),
    near: Color(0xFF7E6E4E),
    nearShade: Color(0xFF625539),
    particle: Color(0xFFD9A02A),
    particleAlt: Color(0xFFCFE9EC),
    wood: Color(0xFF4E3A26),
    foliage: Color(0xFF1F5E3B),
    onSky: Color(0xFFE3ECEA),
    onSkyMuted: Color(0xFFA7BAB6),
    shadowOpacity: 0.35,
  );

  static const _autumnLight = SeasonDecor(
    variant: AppThemeVariant.autumn,
    skyTop: Color(0xFFF7D2B2),
    skyBottom: Color(0xFFFDF3E7),
    glow: Color(0xF2FFD696),
    glowAt: Offset(250, 150),
    far: Color(0xFFEDC9A6),
    farAccent: Color(0xFFE2AE7E),
    mid: Color(0xFFC9692F),
    midAccent: Color(0xFFD9A066),
    near: Color(0xFFB98A4E),
    nearShade: Color(0xFFA3763F),
    particle: Color(0xFFD9772E),
    particleAlt: Color(0xFFB8892A),
    wood: Color(0xFF7A4A2E),
    foliage: Color(0xFFD9772E),
    onSky: Color(0xFF2B2420),
    onSkyMuted: Color(0xFF5A4E46),
    shadowOpacity: 0.2,
  );

  static const _autumnDark = SeasonDecor(
    variant: AppThemeVariant.autumn,
    skyTop: Color(0xFF1D120C),
    skyBottom: Color(0xFF3A2418),
    glow: Color(0x33FFA55F),
    glowAt: Offset(250, 150),
    far: Color(0xFF4A3020),
    farAccent: Color(0xFF5E3A22),
    mid: Color(0xFF8A4420),
    midAccent: Color(0xFF4F3420),
    near: Color(0xFF5A4128),
    nearShade: Color(0xFF47331F),
    particle: Color(0xFFB85E22),
    particleAlt: Color(0xFF9C7422),
    wood: Color(0xFF3A2416),
    foliage: Color(0xFFB85E22),
    onSky: Color(0xFFEEE5DF),
    onSkyMuted: Color(0xFFC1B3A9),
    shadowOpacity: 0.35,
  );
}

extension SeasonDecorX on BuildContext {
  /// Cảnh mùa của theme hiện tại; null khi classic.
  SeasonDecor? get seasonDecor => Theme.of(this).extension<SeasonDecor>();
}
