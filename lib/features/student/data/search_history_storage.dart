import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';

/// Lịch sử tìm kiếm theo từng userId (MASVS-STORAGE: tài khoản khác không đọc được).
class SearchHistoryStorage {
  SearchHistoryStorage([SharedPreferences? prefs]) : _prefs = prefs;

  static const maxItems = 10;
  static const _prefix = 'student_search_history_v1_';

  final SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async =>
      _prefs ?? await SharedPreferences.getInstance();

  static String _key(String userId) =>
      '$_prefix${Uri.encodeComponent(userId)}';

  Future<ApiResult<List<String>>> load(String? userId) async {
    if (userId == null) return const ApiResult.success([]);
    try {
      final prefs = await _instance();
      final saved = prefs.getStringList(_key(userId)) ?? const <String>[];
      return ApiResult.success(saved.take(maxItems).toList());
    } catch (_) {
      return const ApiResult.failure(CacheFailure());
    }
  }

  Future<ApiResult<void>> save(String? userId, List<String> searches) async {
    if (userId == null) return const ApiResult.success(null);
    try {
      final prefs = await _instance();
      final snapshot = searches.take(maxItems).toList();
      final ok = snapshot.isEmpty
          ? await prefs.remove(_key(userId))
          : await prefs.setStringList(_key(userId), snapshot);
      return ok
          ? const ApiResult.success(null)
          : const ApiResult.failure(CacheFailure());
    } catch (_) {
      return const ApiResult.failure(CacheFailure());
    }
  }

  /// Xoá lịch sử của mọi tài khoản trên máy — gọi khi đăng xuất / hết phiên.
  static Future<void> clearAll([SharedPreferences? prefs]) async {
    final instance = prefs ?? await SharedPreferences.getInstance();
    final keys = instance.getKeys().where((k) => k.startsWith(_prefix));
    for (final key in keys.toList()) {
      await instance.remove(key);
    }
  }
}
