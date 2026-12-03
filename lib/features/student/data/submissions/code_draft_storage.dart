import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Nháp code đang làm.
class CodeDraft extends Equatable {
  const CodeDraft({
    required this.language,
    required this.code,
    required this.savedAt,
  });

  final String language;
  final String code;
  final DateTime savedAt;

  @override
  List<Object?> get props => [language, code, savedAt];
}

/// Nháp code theo userId + đề (MASVS-STORAGE: tài khoản khác không đọc được).
class CodeDraftStorage {
  CodeDraftStorage(
    this._prefs, {
    required Future<String?> Function() userId,
    DateTime Function()? clock,
  }) : _userId = userId,
       _clock = clock ?? DateTime.now;

  static const _prefix = 'student_code_draft_v1_';

  /// Nháp cũ hơn mốc này bị dọn khi đọc.
  static const retention = Duration(days: 60);

  final SharedPreferences _prefs;
  final Future<String?> Function() _userId;
  final DateTime Function() _clock;

  Future<String?> _key(String draftKey) async {
    final user = await _userId();
    if (user == null || user.isEmpty) return null;
    final u = Uri.encodeComponent(user);
    return '$_prefix${u}_${Uri.encodeComponent(draftKey)}';
  }

  Future<CodeDraft?> load(String draftKey) async {
    try {
      final key = await _key(draftKey);
      if (key == null) return null;
      final raw = _prefs.getString(key);
      if (raw == null) return null;
      final json = jsonDecode(raw);
      if (json is! Map) return null;
      final code = json['code'];
      final language = json['lang'];
      final savedAt = DateTime.tryParse(json['saved_at']?.toString() ?? '');
      if (code is! String || language is! String || savedAt == null) {
        return null;
      }
      if (_clock().difference(savedAt) > retention) {
        await _prefs.remove(key);
        return null;
      }
      return CodeDraft(language: language, code: code, savedAt: savedAt);
    } catch (_) {
      // Nháp hỏng → bỏ qua, không chặn làm bài
      return null;
    }
  }

  /// Trả về mốc lưu; null khi chưa đăng nhập hoặc lỗi ghi.
  Future<DateTime?> save(String draftKey, String language, String code) async {
    try {
      final key = await _key(draftKey);
      if (key == null) return null;
      final now = _clock();
      await _prefs.setString(
        key,
        jsonEncode({
          'lang': language,
          'code': code,
          'saved_at': now.toIso8601String(),
        }),
      );
      return now;
    } catch (_) {
      return null;
    }
  }

  Future<void> clear(String draftKey) async {
    final key = await _key(draftKey);
    if (key != null) await _prefs.remove(key);
  }
}
