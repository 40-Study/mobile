import 'package:flutter/material.dart';

/// Màu ngữ nghĩa cho màn học tập/thành tích (quiz, bài tập, roadmap cấp độ,
/// tông phụ huynh). Light giữ đúng màu cũ; dark đủ tương phản trên nền tối.
@immutable
class LearningPalette extends ThemeExtension<LearningPalette> {
  const LearningPalette({
    required this.success,
    required this.successBright,
    required this.successText,
    required this.successTextStrong,
    required this.successSurface,
    required this.successSurfaceSoft,
    required this.successBorder,
    required this.danger,
    required this.dangerText,
    required this.dangerSurface,
    required this.warning,
    required this.warningBright,
    required this.warningText,
    required this.warningSurface,
    required this.warningSurfaceSoft,
    required this.info,
    required this.infoStrong,
    required this.infoSurface,
    required this.infoBorder,
    required this.infoFill,
    required this.infoFillBorder,
    required this.tagText,
    required this.tagSurface,
    required this.difficultyHard,
    required this.streakAccent,
    required this.goldLight,
    required this.goldAccent,
    required this.goldDeep,
    required this.onGold,
    required this.goldBorder,
    required this.goldText,
    required this.goldTextStrong,
    required this.goldMutedText,
    required this.goldSurface,
    required this.goldShimmer,
    required this.goldHalo,
    required this.honorCanvasTop,
    required this.honorCanvasMid,
    required this.honorCanvasBottom,
    required this.honorCanvasBorder,
    required this.xpStart,
    required this.xpMid,
    required this.xpEnd,
    required this.xpOrb,
    required this.bannerStart,
    required this.bannerEnd,
    required this.bannerTrophy,
    required this.bannerRing,
  });

  // Trạng thái đúng/đạt (emerald)
  /// Icon/nhãn đúng, đạt.
  final Color success;

  /// Chấm/thanh tiến độ đạt.
  final Color successBright;

  /// Chữ trên nền success.
  final Color successText;

  /// Chữ đậm trên nền success.
  final Color successTextStrong;

  /// Nền chip/khối đạt.
  final Color successSurface;

  /// Nền nhạt hơn successSurface.
  final Color successSurfaceSoft;

  /// Viền khối đạt.
  final Color successBorder;

  // Trạng thái sai (red)
  /// Icon/nhãn sai, trượt.
  final Color danger;

  /// Chữ trên nền danger.
  final Color dangerText;

  /// Nền lựa chọn sai.
  final Color dangerSurface;

  // Cảnh báo / cần cố gắng (amber)
  /// Chữ/icon cần cố gắng.
  final Color warning;

  /// Chấm/thanh cảnh báo.
  final Color warningBright;

  /// Chữ trên warningSurface.
  final Color warningText;

  /// Nền cảnh báo.
  final Color warningSurface;

  /// Nền cảnh báo nhạt.
  final Color warningSurfaceSoft;

  // Thông tin / học thuật (blue)
  /// Icon/chữ nhấn học thuật.
  final Color info;

  /// Chữ đậm học thuật.
  final Color infoStrong;

  /// Nền khối thông tin.
  final Color infoSurface;

  /// Viền khối thông tin.
  final Color infoBorder;

  /// Nền đặc có chữ trắng (giữ ở dark).
  final Color infoFill;

  /// Viền của infoFill.
  final Color infoFillBorder;

  // Nhãn phụ (indigo/violet/orange)
  /// Chữ tag (vd chọn nhiều đáp án).
  final Color tagText;

  /// Nền tag.
  final Color tagSurface;

  /// Độ khó nâng cao.
  final Color difficultyHard;

  /// Icon chuỗi ngày học.
  final Color streakAccent;

  // Vàng danh hiệu (roadmap cấp độ)
  /// Điểm sáng gradient vàng (giữ ở dark).
  final Color goldLight;

  /// Vàng chính của huy hiệu (giữ ở dark).
  final Color goldAccent;

  /// Vàng đậm cho gradient/bóng (giữ ở dark).
  final Color goldDeep;

  /// Icon/viền trên khối vàng.
  final Color onGold;

  /// Viền mốc đã qua.
  final Color goldBorder;

  /// Chữ cấp độ.
  final Color goldText;

  /// Số XP lớn.
  final Color goldTextStrong;

  /// Chữ mốc đã qua.
  final Color goldMutedText;

  /// Nền chip/mốc vàng.
  final Color goldSurface;

  /// Vệt sáng chạy trên đường đã qua.
  final Color goldShimmer;

  /// Vầng hào quang ngoài (alpha đặt ở widget).
  final Color goldHalo;

  /// Gradient nền khay danh dự (light).
  final Color honorCanvasTop;

  /// Gradient nền khay danh dự (light).
  final Color honorCanvasMid;

  /// Gradient nền khay danh dự (light).
  final Color honorCanvasBottom;

  /// Viền khay danh dự.
  final Color honorCanvasBorder;

  // Thanh XP (gradient năng lượng)
  /// Đầu gradient XP.
  final Color xpStart;

  /// Giữa gradient XP.
  final Color xpMid;

  /// Cuối gradient XP / glow.
  final Color xpEnd;

  /// Hạt dẫn đường.
  final Color xpOrb;

  // Banner bài tập (lesson exercise)
  /// Đầu gradient banner (chữ trắng).
  final Color bannerStart;

  /// Cuối gradient banner.
  final Color bannerEnd;

  /// Cúp trên banner.
  final Color bannerTrophy;

  /// Vòng tiến độ trên banner.
  final Color bannerRing;

  static const light = LearningPalette(
    success: Color(0xFF059669),
    successBright: Color(0xFF10B981),
    successText: Color(0xFF047857),
    successTextStrong: Color(0xFF065F46),
    successSurface: Color(0xFFECFDF5),
    successSurfaceSoft: Color(0xFFF0FDF4),
    successBorder: Color(0xFF6EE7B7),
    danger: Color(0xFFDC2626),
    dangerText: Color(0xFF991B1B),
    dangerSurface: Color(0xFFFEF2F2),
    warning: Color(0xFFD97706),
    warningBright: Color(0xFFF59E0B),
    warningText: Color(0xFF92400E),
    warningSurface: Color(0xFFFEF3C7),
    warningSurfaceSoft: Color(0xFFFFFBEB),
    info: Color(0xFF2563EB),
    infoStrong: Color(0xFF1D4ED8),
    infoSurface: Color(0xFFEFF6FF),
    infoBorder: Color(0xFFBFDBFE),
    infoFill: Color(0xFF2563EB),
    infoFillBorder: Color(0xFF1D4ED8),
    tagText: Color(0xFF4F46E5),
    tagSurface: Color(0xFFEEF2FF),
    difficultyHard: Color(0xFF8B5CF6),
    streakAccent: Color(0xFFEA580C),
    goldLight: Color(0xFFFDE68A),
    goldAccent: Color(0xFFF59E0B),
    goldDeep: Color(0xFFD97706),
    onGold: Color(0xFFFFFBEB),
    goldBorder: Color(0xFFD97706),
    goldText: Color(0xFFB45309),
    goldTextStrong: Color(0xFFD97706),
    goldMutedText: Color(0xFF92400E),
    goldSurface: Color(0xFFFEF3C7),
    goldShimmer: Color(0xFFFEF3C7),
    goldHalo: Color(0xFFF59E0B),
    honorCanvasTop: Color(0xFFFFFDF5),
    honorCanvasMid: Color(0xFFFEF3C7),
    honorCanvasBottom: Color(0xFFF0FDF4),
    honorCanvasBorder: Color(0xB3FDE68A),
    xpStart: Color(0xFF2563EB),
    xpMid: Color(0xFF4F46E5),
    xpEnd: Color(0xFF38BDF8),
    xpOrb: Color(0xFF67E8F9),
    bannerStart: Color(0xFF3D5FC4),
    bannerEnd: Color(0xFF2E4899),
    bannerTrophy: Color(0xFFFDE047),
    bannerRing: Color(0xFF34D399),
  );

  static const dark = LearningPalette(
    success: Color(0xFF34D399),
    successBright: Color(0xFF34D399),
    successText: Color(0xFF6EE7B7),
    successTextStrong: Color(0xFFA7F3D0),
    successSurface: Color(0x4D064E3B),
    successSurfaceSoft: Color(0x33064E3B),
    successBorder: Color(0x80059669),
    danger: Color(0xFFF87171),
    dangerText: Color(0xFFFECACA),
    dangerSurface: Color(0x4D7F1D1D),
    warning: Color(0xFFFBBF24),
    warningBright: Color(0xFFFBBF24),
    warningText: Color(0xFFFCD34D),
    warningSurface: Color(0x4D78350F),
    warningSurfaceSoft: Color(0x4D78350F),
    info: Color(0xFF60A5FA),
    infoStrong: Color(0xFF93C5FD),
    infoSurface: Color(0x4D1E3A8A),
    infoBorder: Color(0x661E40AF),
    infoFill: Color(0xFF2563EB),
    infoFillBorder: Color(0xFF1D4ED8),
    tagText: Color(0xFFA5B4FC),
    tagSurface: Color(0x4D312E81),
    difficultyHard: Color(0xFFA78BFA),
    streakAccent: Color(0xFFFB923C),
    goldLight: Color(0xFFFDE68A),
    goldAccent: Color(0xFFF59E0B),
    goldDeep: Color(0xFFD97706),
    onGold: Color(0xFFFFFBEB),
    goldBorder: Color(0xFFF59E0B),
    goldText: Color(0xFFFBBF24),
    goldTextStrong: Color(0xFFFBBF24),
    goldMutedText: Color(0xFF94A3B8),
    goldSurface: Color(0x4D78350F),
    goldShimmer: Color(0xFFFEF3C7),
    goldHalo: Color(0xFFFEF3C7),
    honorCanvasTop: Color(0xFF0F172A),
    honorCanvasMid: Color(0xFF1E293B),
    honorCanvasBottom: Color(0xFF0F172A),
    honorCanvasBorder: Color(0x33F1F5F9),
    xpStart: Color(0xFF2563EB),
    xpMid: Color(0xFF4F46E5),
    xpEnd: Color(0xFF38BDF8),
    xpOrb: Color(0xFF67E8F9),
    bannerStart: Color(0xFF283866),
    bannerEnd: Color(0xFF1B2A55),
    bannerTrophy: Color(0xFFFDE047),
    bannerRing: Color(0xFF34D399),
  );

  @override
  LearningPalette copyWith({
    Color? success,
    Color? successBright,
    Color? successText,
    Color? successTextStrong,
    Color? successSurface,
    Color? successSurfaceSoft,
    Color? successBorder,
    Color? danger,
    Color? dangerText,
    Color? dangerSurface,
    Color? warning,
    Color? warningBright,
    Color? warningText,
    Color? warningSurface,
    Color? warningSurfaceSoft,
    Color? info,
    Color? infoStrong,
    Color? infoSurface,
    Color? infoBorder,
    Color? infoFill,
    Color? infoFillBorder,
    Color? tagText,
    Color? tagSurface,
    Color? difficultyHard,
    Color? streakAccent,
    Color? goldLight,
    Color? goldAccent,
    Color? goldDeep,
    Color? onGold,
    Color? goldBorder,
    Color? goldText,
    Color? goldTextStrong,
    Color? goldMutedText,
    Color? goldSurface,
    Color? goldShimmer,
    Color? goldHalo,
    Color? honorCanvasTop,
    Color? honorCanvasMid,
    Color? honorCanvasBottom,
    Color? honorCanvasBorder,
    Color? xpStart,
    Color? xpMid,
    Color? xpEnd,
    Color? xpOrb,
    Color? bannerStart,
    Color? bannerEnd,
    Color? bannerTrophy,
    Color? bannerRing,
  }) {
    return LearningPalette(
      success: success ?? this.success,
      successBright: successBright ?? this.successBright,
      successText: successText ?? this.successText,
      successTextStrong: successTextStrong ?? this.successTextStrong,
      successSurface: successSurface ?? this.successSurface,
      successSurfaceSoft: successSurfaceSoft ?? this.successSurfaceSoft,
      successBorder: successBorder ?? this.successBorder,
      danger: danger ?? this.danger,
      dangerText: dangerText ?? this.dangerText,
      dangerSurface: dangerSurface ?? this.dangerSurface,
      warning: warning ?? this.warning,
      warningBright: warningBright ?? this.warningBright,
      warningText: warningText ?? this.warningText,
      warningSurface: warningSurface ?? this.warningSurface,
      warningSurfaceSoft: warningSurfaceSoft ?? this.warningSurfaceSoft,
      info: info ?? this.info,
      infoStrong: infoStrong ?? this.infoStrong,
      infoSurface: infoSurface ?? this.infoSurface,
      infoBorder: infoBorder ?? this.infoBorder,
      infoFill: infoFill ?? this.infoFill,
      infoFillBorder: infoFillBorder ?? this.infoFillBorder,
      tagText: tagText ?? this.tagText,
      tagSurface: tagSurface ?? this.tagSurface,
      difficultyHard: difficultyHard ?? this.difficultyHard,
      streakAccent: streakAccent ?? this.streakAccent,
      goldLight: goldLight ?? this.goldLight,
      goldAccent: goldAccent ?? this.goldAccent,
      goldDeep: goldDeep ?? this.goldDeep,
      onGold: onGold ?? this.onGold,
      goldBorder: goldBorder ?? this.goldBorder,
      goldText: goldText ?? this.goldText,
      goldTextStrong: goldTextStrong ?? this.goldTextStrong,
      goldMutedText: goldMutedText ?? this.goldMutedText,
      goldSurface: goldSurface ?? this.goldSurface,
      goldShimmer: goldShimmer ?? this.goldShimmer,
      goldHalo: goldHalo ?? this.goldHalo,
      honorCanvasTop: honorCanvasTop ?? this.honorCanvasTop,
      honorCanvasMid: honorCanvasMid ?? this.honorCanvasMid,
      honorCanvasBottom: honorCanvasBottom ?? this.honorCanvasBottom,
      honorCanvasBorder: honorCanvasBorder ?? this.honorCanvasBorder,
      xpStart: xpStart ?? this.xpStart,
      xpMid: xpMid ?? this.xpMid,
      xpEnd: xpEnd ?? this.xpEnd,
      xpOrb: xpOrb ?? this.xpOrb,
      bannerStart: bannerStart ?? this.bannerStart,
      bannerEnd: bannerEnd ?? this.bannerEnd,
      bannerTrophy: bannerTrophy ?? this.bannerTrophy,
      bannerRing: bannerRing ?? this.bannerRing,
    );
  }

  @override
  LearningPalette lerp(ThemeExtension<LearningPalette>? other, double t) {
    if (other is! LearningPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return LearningPalette(
      success: l(success, other.success),
      successBright: l(successBright, other.successBright),
      successText: l(successText, other.successText),
      successTextStrong: l(successTextStrong, other.successTextStrong),
      successSurface: l(successSurface, other.successSurface),
      successSurfaceSoft: l(successSurfaceSoft, other.successSurfaceSoft),
      successBorder: l(successBorder, other.successBorder),
      danger: l(danger, other.danger),
      dangerText: l(dangerText, other.dangerText),
      dangerSurface: l(dangerSurface, other.dangerSurface),
      warning: l(warning, other.warning),
      warningBright: l(warningBright, other.warningBright),
      warningText: l(warningText, other.warningText),
      warningSurface: l(warningSurface, other.warningSurface),
      warningSurfaceSoft: l(warningSurfaceSoft, other.warningSurfaceSoft),
      info: l(info, other.info),
      infoStrong: l(infoStrong, other.infoStrong),
      infoSurface: l(infoSurface, other.infoSurface),
      infoBorder: l(infoBorder, other.infoBorder),
      infoFill: l(infoFill, other.infoFill),
      infoFillBorder: l(infoFillBorder, other.infoFillBorder),
      tagText: l(tagText, other.tagText),
      tagSurface: l(tagSurface, other.tagSurface),
      difficultyHard: l(difficultyHard, other.difficultyHard),
      streakAccent: l(streakAccent, other.streakAccent),
      goldLight: l(goldLight, other.goldLight),
      goldAccent: l(goldAccent, other.goldAccent),
      goldDeep: l(goldDeep, other.goldDeep),
      onGold: l(onGold, other.onGold),
      goldBorder: l(goldBorder, other.goldBorder),
      goldText: l(goldText, other.goldText),
      goldTextStrong: l(goldTextStrong, other.goldTextStrong),
      goldMutedText: l(goldMutedText, other.goldMutedText),
      goldSurface: l(goldSurface, other.goldSurface),
      goldShimmer: l(goldShimmer, other.goldShimmer),
      goldHalo: l(goldHalo, other.goldHalo),
      honorCanvasTop: l(honorCanvasTop, other.honorCanvasTop),
      honorCanvasMid: l(honorCanvasMid, other.honorCanvasMid),
      honorCanvasBottom: l(honorCanvasBottom, other.honorCanvasBottom),
      honorCanvasBorder: l(honorCanvasBorder, other.honorCanvasBorder),
      xpStart: l(xpStart, other.xpStart),
      xpMid: l(xpMid, other.xpMid),
      xpEnd: l(xpEnd, other.xpEnd),
      xpOrb: l(xpOrb, other.xpOrb),
      bannerStart: l(bannerStart, other.bannerStart),
      bannerEnd: l(bannerEnd, other.bannerEnd),
      bannerTrophy: l(bannerTrophy, other.bannerTrophy),
      bannerRing: l(bannerRing, other.bannerRing),
    );
  }
}

extension LearningPaletteX on BuildContext {
  /// Palette học tập; thiếu trong theme (test cũ) thì fallback theo độ sáng.
  LearningPalette get learningPalette {
    final theme = Theme.of(this);
    return theme.extension<LearningPalette>() ??
        (theme.brightness == Brightness.dark
            ? LearningPalette.dark
            : LearningPalette.light);
  }
}
