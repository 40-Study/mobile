/// Chủ đề giao diện user tự chọn trong Cài đặt.
///
/// [classic] là giao diện gốc, mặc định khi user chưa chọn. Các chủ đề mùa
/// chỉ đổi màu thương hiệu và decor; màu ngữ nghĩa (đúng/sai, streak, huy
/// chương) giữ nguyên.
enum AppThemeVariant {
  classic,
  winter,
  spring,
  summer,
  autumn;

  bool get isSeasonal => this != AppThemeVariant.classic;

  /// Đọc giá trị đã lưu (theo `name`); lạ hoặc null thì về [classic].
  static AppThemeVariant fromName(String? value) {
    for (final variant in AppThemeVariant.values) {
      if (variant.name == value) return variant;
    }
    return AppThemeVariant.classic;
  }
}
