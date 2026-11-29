import 'package:shared_preferences/shared_preferences.dart';

/// Lưu ngôn ngữ người dùng chọn; null = theo ngôn ngữ máy.
abstract class LocaleStorage {
  String? getLanguageCode();

  Future<void> saveLanguageCode(String? code);
}

class SharedPreferencesLocaleStorage implements LocaleStorage {
  SharedPreferencesLocaleStorage(this._prefs);

  static const _key = 'app_locale';

  final SharedPreferences _prefs;

  @override
  String? getLanguageCode() => _prefs.getString(_key);

  @override
  Future<void> saveLanguageCode(String? code) async {
    if (code == null) {
      await _prefs.remove(_key);
    } else {
      await _prefs.setString(_key, code);
    }
  }
}
