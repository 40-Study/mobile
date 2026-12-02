import 'package:flutter/material.dart';

/// Vai trò người dùng, quyết định màu nhấn của dải nền và nav.
enum AppRole { student, parent, teacher }

/// Token màu bổ sung ngoài ColorScheme (đúng/sai, chuỗi ngày, vai trò, lip).
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.primaryLip,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.successLip,
    required this.streak,
    required this.streakContainer,
    required this.warning,
    required this.warningText,
    required this.errorLip,
    required this.parent,
    required this.parentContainer,
    required this.teacher,
    required this.teacherContainer,
    required this.medalGold,
    required this.medalGoldDeep,
    required this.medalSilver,
    required this.medalSilverDeep,
    required this.medalBronze,
    required this.medalBronzeDeep,
    required this.onMedal,
    required this.certPaper,
    required this.certInk,
    required this.certGold,
    required this.certGoldLight,
    required this.certMuted,
  });

  /// Cạnh dưới nút primary, tạo độ dày kiểu "pressable".
  final Color primaryLip;
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color successLip;

  /// Chuỗi ngày học, đi muộn.
  final Color streak;
  final Color streakContainer;

  /// Cảnh báo nhẹ (vắng chưa xin phép, đi muộn): [warning] cho chấm/viền,
  /// [warningText] cho chữ. Đỏ (error) dành cho quá hạn/lỗi.
  final Color warning;
  final Color warningText;
  final Color errorLip;
  final Color parent;
  final Color parentContainer;
  final Color teacher;
  final Color teacherContainer;

  /// Huy chương top 1-2-3 (bảng xếp hạng); bản Deep cho bóng/lip.
  final Color medalGold;
  final Color medalGoldDeep;
  final Color medalSilver;
  final Color medalSilverDeep;
  final Color medalBronze;
  final Color medalBronzeDeep;

  /// Chữ/số trên nền huy chương.
  final Color onMedal;

  /// Giấy chứng chỉ: luôn sáng ở cả 2 theme.
  final Color certPaper;
  final Color certInk;
  final Color certGold;
  final Color certGoldLight;
  final Color certMuted;

  static const light = AppTokens(
    primaryLip: Color(0xFF2B469C),
    success: Color(0xFF12803F),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFE2F6E9),
    onSuccessContainer: Color(0xFF0D5C2E),
    successLip: Color(0xFF0D6A34),
    streak: Color(0xFFA35700),
    streakContainer: Color(0xFFFFF0DA),
    warning: Color(0xFFD9822B),
    warningText: Color(0xFFB86A12),
    errorLip: Color(0xFF9E1F24),
    parent: Color(0xFF08706A),
    parentContainer: Color(0xFFDFF4F0),
    teacher: Color(0xFF9A5A06),
    teacherContainer: Color(0xFFFFF0D9),
    medalGold: Color(0xFFF2B630),
    medalGoldDeep: Color(0xFFB9831A),
    medalSilver: Color(0xFFB9C2D3),
    medalSilverDeep: Color(0xFF7D879B),
    medalBronze: Color(0xFFD98B52),
    medalBronzeDeep: Color(0xFF9A5A2C),
    onMedal: Color(0xFF2B1D00),
    certPaper: Color(0xFFFFFDF6),
    certInk: Color(0xFF18223D),
    certGold: Color(0xFFA8823A),
    certGoldLight: Color(0xFFD8BC74),
    certMuted: Color(0xFF5F6474),
  );

  static const dark = AppTokens(
    primaryLip: Color(0xFF5B72D4),
    success: Color(0xFF4ADE80),
    onSuccess: Color(0xFF00391A),
    successContainer: Color(0xFF123020),
    onSuccessContainer: Color(0xFFB7F5CD),
    successLip: Color(0xFF22A85A),
    streak: Color(0xFFFFB547),
    streakContainer: Color(0xFF3A2A10),
    warning: Color(0xFFF0A65A),
    warningText: Color(0xFFF0A65A),
    errorLip: Color(0xFFC8585D),
    parent: Color(0xFF6FD6C8),
    parentContainer: Color(0xFF123430),
    teacher: Color(0xFFF3C17E),
    teacherContainer: Color(0xFF3A2C14),
    // Huy chương, giấy chứng chỉ giữ nguyên ở dark
    medalGold: Color(0xFFF2B630),
    medalGoldDeep: Color(0xFFB9831A),
    medalSilver: Color(0xFFB9C2D3),
    medalSilverDeep: Color(0xFF7D879B),
    medalBronze: Color(0xFFD98B52),
    medalBronzeDeep: Color(0xFF9A5A2C),
    onMedal: Color(0xFF2B1D00),
    certPaper: Color(0xFFFFFDF6),
    certInk: Color(0xFF18223D),
    certGold: Color(0xFFA8823A),
    certGoldLight: Color(0xFFD8BC74),
    certMuted: Color(0xFF5F6474),
  );

  /// Màu nhấn theo vai trò; học sinh dùng primary của ColorScheme.
  Color roleColor(AppRole role, ColorScheme scheme) => switch (role) {
    AppRole.student => scheme.primary,
    AppRole.parent => parent,
    AppRole.teacher => teacher,
  };

  Color roleContainer(AppRole role, ColorScheme scheme) => switch (role) {
    AppRole.student => scheme.primaryContainer,
    AppRole.parent => parentContainer,
    AppRole.teacher => teacherContainer,
  };

  /// Nền dải màu đầu tab: light = màu đậm, dark = container.
  Color roleBand(AppRole role, ColorScheme scheme) =>
      scheme.brightness == Brightness.dark
      ? roleContainer(role, scheme)
      : roleColor(role, scheme);

  /// Chữ/icon trên [roleBand].
  Color onRoleBand(AppRole role, ColorScheme scheme) => switch (role) {
    AppRole.student =>
      scheme.brightness == Brightness.dark
          ? scheme.onPrimaryContainer
          : scheme.onPrimary,
    _ =>
      scheme.brightness == Brightness.dark
          ? roleColor(role, scheme)
          : scheme.surface,
  };

  /// Chuyển sắc chéo của dải: sáng hơn ở góc trên trái, tối hơn góc dưới.
  LinearGradient roleBandGradient(AppRole role, ColorScheme scheme) {
    final base = roleBand(role, scheme);
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(base, const Color(0xFFFFFFFF), 0.12)!,
        base,
        Color.lerp(base, const Color(0xFF000000), 0.14)!,
      ],
      stops: const [0, 0.55, 1],
    );
  }

  /// Màu huy chương theo hạng 1-3 (null nếu ngoài top 3).
  ({Color fill, Color deep})? medalFor(int rank) => switch (rank) {
    1 => (fill: medalGold, deep: medalGoldDeep),
    2 => (fill: medalSilver, deep: medalSilverDeep),
    3 => (fill: medalBronze, deep: medalBronzeDeep),
    _ => null,
  };

  @override
  AppTokens copyWith({
    Color? primaryLip,
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? successLip,
    Color? streak,
    Color? streakContainer,
    Color? warning,
    Color? warningText,
    Color? errorLip,
    Color? parent,
    Color? parentContainer,
    Color? teacher,
    Color? teacherContainer,
    Color? medalGold,
    Color? medalGoldDeep,
    Color? medalSilver,
    Color? medalSilverDeep,
    Color? medalBronze,
    Color? medalBronzeDeep,
    Color? onMedal,
    Color? certPaper,
    Color? certInk,
    Color? certGold,
    Color? certGoldLight,
    Color? certMuted,
  }) {
    return AppTokens(
      primaryLip: primaryLip ?? this.primaryLip,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      successLip: successLip ?? this.successLip,
      streak: streak ?? this.streak,
      streakContainer: streakContainer ?? this.streakContainer,
      warning: warning ?? this.warning,
      warningText: warningText ?? this.warningText,
      errorLip: errorLip ?? this.errorLip,
      parent: parent ?? this.parent,
      parentContainer: parentContainer ?? this.parentContainer,
      teacher: teacher ?? this.teacher,
      teacherContainer: teacherContainer ?? this.teacherContainer,
      medalGold: medalGold ?? this.medalGold,
      medalGoldDeep: medalGoldDeep ?? this.medalGoldDeep,
      medalSilver: medalSilver ?? this.medalSilver,
      medalSilverDeep: medalSilverDeep ?? this.medalSilverDeep,
      medalBronze: medalBronze ?? this.medalBronze,
      medalBronzeDeep: medalBronzeDeep ?? this.medalBronzeDeep,
      onMedal: onMedal ?? this.onMedal,
      certPaper: certPaper ?? this.certPaper,
      certInk: certInk ?? this.certInk,
      certGold: certGold ?? this.certGold,
      certGoldLight: certGoldLight ?? this.certGoldLight,
      certMuted: certMuted ?? this.certMuted,
    );
  }

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppTokens(
      primaryLip: l(primaryLip, other.primaryLip),
      success: l(success, other.success),
      onSuccess: l(onSuccess, other.onSuccess),
      successContainer: l(successContainer, other.successContainer),
      onSuccessContainer: l(onSuccessContainer, other.onSuccessContainer),
      successLip: l(successLip, other.successLip),
      streak: l(streak, other.streak),
      streakContainer: l(streakContainer, other.streakContainer),
      warning: l(warning, other.warning),
      warningText: l(warningText, other.warningText),
      errorLip: l(errorLip, other.errorLip),
      parent: l(parent, other.parent),
      parentContainer: l(parentContainer, other.parentContainer),
      teacher: l(teacher, other.teacher),
      teacherContainer: l(teacherContainer, other.teacherContainer),
      medalGold: l(medalGold, other.medalGold),
      medalGoldDeep: l(medalGoldDeep, other.medalGoldDeep),
      medalSilver: l(medalSilver, other.medalSilver),
      medalSilverDeep: l(medalSilverDeep, other.medalSilverDeep),
      medalBronze: l(medalBronze, other.medalBronze),
      medalBronzeDeep: l(medalBronzeDeep, other.medalBronzeDeep),
      onMedal: l(onMedal, other.onMedal),
      certPaper: l(certPaper, other.certPaper),
      certInk: l(certInk, other.certInk),
      certGold: l(certGold, other.certGold),
      certGoldLight: l(certGoldLight, other.certGoldLight),
      certMuted: l(certMuted, other.certMuted),
    );
  }
}

extension AppTokensX on BuildContext {
  /// Token mở rộng; fallback light nếu theme chưa đăng ký (test cũ).
  AppTokens get tokens =>
      Theme.of(this).extension<AppTokens>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppTokens.dark
          : AppTokens.light);
}

/// Thời lượng và đường cong chuyển động dùng chung.
abstract final class AppMotion {
  static const fast = Duration(milliseconds: 120);
  static const medium = Duration(milliseconds: 300);
  static const slow = Duration(milliseconds: 700);
  static const emphasis = Duration(milliseconds: 900);

  /// Độ trễ giữa các phần tử khi hiện lần lượt.
  static const stagger = Duration(milliseconds: 50);

  static const standard = Curves.easeOutCubic;
  static const bounce = Curves.easeOutBack;

  /// Tắt animation khi người dùng bật giảm chuyển động.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Trả về Duration.zero nếu cần giảm chuyển động.
  static Duration of(BuildContext context, Duration d) =>
      reduced(context) ? Duration.zero : d;
}

/// Font family đóng gói trong pubspec.
abstract final class AppFonts {
  static const display = 'Nunito';
  static const body = 'BeVietnamPro';

  /// Serif cho giấy chứng chỉ (variable font, trục wght 400-900).
  static const serif = 'PlayfairDisplay';

  /// Style serif; đặt cả fontVariations để variable font đổi đậm nhạt.
  static TextStyle serifStyle({
    FontWeight weight = FontWeight.w400,
    bool italic = false,
  }) => TextStyle(
    fontFamily: serif,
    fontWeight: weight,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
  );
}
