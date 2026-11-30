import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/features/student/data/contests/contest_models.dart';

/// Nháp đáp án theo userId + attempt_id (MASVS-STORAGE: user khác không đọc).
///
/// Chỉ lưu id lựa chọn/text đã nhập + deadline để dọn; xoá khi nộp xong hoặc quá hạn.
class ContestDraftStorage {
  ContestDraftStorage(
    this._prefs, {
    required Future<String?> Function() userId,
    DateTime Function()? clock,
  }) : _userId = userId,
       _clock = clock ?? DateTime.now;

  static const _prefix = 'student_contest_draft_v1_';

  /// Giữ thêm sau deadline để chịu được lệch giờ máy; quá mốc này coi như rác.
  static const retention = Duration(days: 1);

  final SharedPreferences _prefs;
  final Future<String?> Function() _userId;
  final DateTime Function() _clock;

  static String _userPrefix(String userId) =>
      '$_prefix${Uri.encodeComponent(userId)}_';

  Future<String?> _key(String attemptId) async {
    final user = await _userId();
    if (user == null || user.isEmpty) return null;
    return '${_userPrefix(user)}${Uri.encodeComponent(attemptId)}';
  }

  Future<Map<String, ContestAnswerDraft>> load(String attemptId) async {
    try {
      final key = await _key(attemptId);
      if (key == null) return {};
      final raw = _prefs.getString(key);
      if (raw == null) return {};
      final json = jsonDecode(raw);
      if (json is! Map) return {};
      final answers = json['answers'];
      if (answers is! Map) return {};
      final out = <String, ContestAnswerDraft>{};
      answers.forEach((qid, value) {
        if (qid is! String || value is! Map) return;
        final selected = value['s'];
        final text = value['t'];
        out[qid] = ContestAnswerDraft(
          selected: selected is List
              ? selected.whereType<String>().toList()
              : const [],
          text: text is String ? text : '',
        );
      });
      return out;
    } catch (_) {
      // Nháp hỏng → làm bài bình thường, không chặn
      return {};
    }
  }

  Future<void> save(
    String attemptId,
    Map<String, ContestAnswerDraft> answers, {
    DateTime? deadline,
  }) async {
    try {
      final key = await _key(attemptId);
      if (key == null) return;
      await _prefs.setString(
        key,
        jsonEncode({
          if (deadline != null) 'deadline_at': deadline.toIso8601String(),
          'answers': {
            for (final e in answers.entries)
              if (e.value.isAnswered)
                e.key: {'s': e.value.selected, 't': e.value.text},
          },
        }),
      );
    } catch (_) {
      // Lỗi ghi đĩa: chỉ mất khả năng khôi phục
    }
  }

  Future<void> clear(String attemptId) async {
    try {
      final key = await _key(attemptId);
      if (key != null) await _prefs.remove(key);
    } catch (_) {}
  }

  /// Dọn nháp quá hạn của user hiện tại.
  Future<void> pruneExpired() async {
    try {
      final user = await _userId();
      if (user == null || user.isEmpty) return;
      final prefix = _userPrefix(user);
      final now = _clock();
      final keys = _prefs.getKeys().where((k) => k.startsWith(prefix));
      for (final key in keys.toList()) {
        // Lỗi từng nháp (JSON hỏng, sai kiểu) không được dừng dọn các nháp khác
        try {
          final raw = _prefs.getString(key);
          final json = raw == null ? null : jsonDecode(raw);
          final deadline = json is Map && json['deadline_at'] is String
              ? DateTime.tryParse(json['deadline_at'] as String)
              : null;
          if (deadline == null || now.isAfter(deadline.add(retention))) {
            await _prefs.remove(key);
          }
        } catch (_) {
          // Nháp hỏng không khôi phục được → xoá
          try {
            await _prefs.remove(key);
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  /// Xoá nháp của mọi tài khoản — nên gọi khi đăng xuất.
  static Future<void> clearAll([SharedPreferences? prefs]) async {
    final instance = prefs ?? await SharedPreferences.getInstance();
    final keys = instance.getKeys().where((k) => k.startsWith(_prefix));
    for (final key in keys.toList()) {
      await instance.remove(key);
    }
  }
}
