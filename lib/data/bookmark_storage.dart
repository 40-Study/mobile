import 'package:shared_preferences/shared_preferences.dart';

/// Bookmark local cũ (key `bookmarks`), đã thay bằng wishlist server.
///
/// Dữ liệu cũ không lưu owner id nên không xác định được chủ tài khoản:
/// không migrate/upload, chỉ xóa (khi dùng wishlist lần đầu và khi logout).
abstract class BookmarkStorage {
  Future<void> clear();
}

class SharedPreferencesBookmarkStorage implements BookmarkStorage {
  SharedPreferencesBookmarkStorage(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'bookmarks';

  @override
  Future<void> clear() async {
    await _prefs.remove(_key);
  }
}
