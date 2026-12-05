import 'package:shared_preferences/shared_preferences.dart';

/// Owner (chủ) của dữ liệu cục bộ không gắn user id: mục tiêu ngày, khoá học
/// gần nhất, bookmark cũ. Không bị xoá khi hết phiên, để biết người đăng nhập
/// tiếp theo có phải người cũ không (máy dùng chung trong gia đình).
abstract final class LocalDataOwner {
  static const _key = 'local_data_owner_id';

  // Single-flight: các lần claim chạy tuần tự, không xoá chồng nhau.
  // Chỉ giữ Future khi đang chạy, không giữ Future đã xong qua các zone.
  static Future<void>? _inFlight;

  /// Ghi [userId] làm chủ. Chủ trước là người khác thì gọi [clearPrevious]
  /// trước; chỉ ghi chủ mới khi nó trả `true`, lỗi thì giữ chủ cũ để lần
  /// đăng nhập sau thử lại. Chưa có chủ (bản cũ) thì chỉ ghi, giữ dữ liệu.
  static Future<void> claim(
    String userId,
    Future<bool> Function() clearPrevious, [
    SharedPreferences? prefs,
  ]) async {
    while (_inFlight != null) {
      try {
        await _inFlight;
      } catch (_) {
        // Lỗi của lượt trước không chặn lượt này
      }
    }
    final run = _claim(userId, clearPrevious, prefs);
    _inFlight = run;
    try {
      await run;
    } finally {
      if (identical(_inFlight, run)) _inFlight = null;
    }
  }

  static Future<void> _claim(
    String userId,
    Future<bool> Function() clearPrevious,
    SharedPreferences? prefs,
  ) async {
    if (userId.isEmpty) return;
    final instance = prefs ?? await SharedPreferences.getInstance();
    final previous = instance.getString(_key);
    if (previous == userId) return;
    if (previous != null && !await clearPrevious()) return;
    await instance.setString(_key, userId);
  }
}
