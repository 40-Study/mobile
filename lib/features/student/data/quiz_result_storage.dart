import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';

@lazySingleton
class QuizResultStorage {
  static const _prefix = 'quiz_attempts_v3_';
  static const _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accountName: 'quiz_attempts',
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );

  Future<void> _pending = Future.value();

  String _key(String userId, String quizId) => '$_prefix${userId}_$quizId';

  Future<void> saveProgress(String userId, QuizProgress progress) async {
    if (userId.isEmpty) return;
    await _enqueue(() async {
      await _dropPlaintext();
      await _secure.write(
        key: _key(userId, progress.quizId),
        value: jsonEncode({
          'user_id': userId,
          'attempts': progress.attempts
              .map((attempt) => attempt.toJson())
              .toList(),
        }),
      );
    });
  }

  Future<QuizProgress?> getProgress(String userId, String quizId) async {
    if (userId.isEmpty) return null;
    QuizProgress? progress;
    await _enqueue(() async {
      await _dropPlaintext();
      final key = _key(userId, quizId);
      final raw = await _secure.read(key: key);
      if (raw == null) return;
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        if (data['user_id'] == userId) {
          progress = QuizProgress.fromAttempts(
            quizId,
            data['attempts'] as List<dynamic>,
            isVerified: false,
          );
          return;
        }
      } catch (_) {
        // Xóa cache hỏng.
      }
      await _secure.delete(key: key);
    });
    return progress;
  }

  Future<void> clear() => _enqueue(() async {
    await _dropPlaintext();
    final entries = await _secure.readAll();
    // Copy keys trước khi delete, tránh concurrent modification
    for (final key
        in entries.keys.where((key) => key.startsWith(_prefix)).toList()) {
      await _secure.delete(key: key);
    }
  });

  Future<void> _dropPlaintext() async {
    await removeLegacyResults(await SharedPreferences.getInstance());
  }

  static Future<void> removeLegacyResults(SharedPreferences prefs) async {
    final keys = prefs.getKeys().where(
      (key) =>
          key.startsWith('quiz_result_') || key.startsWith('quiz_attempts_v2_'),
    );
    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  // Serialize cache I/O để logout không bị write cũ ghi lại sau clear.
  Future<void> _enqueue(Future<void> Function() operation) {
    final next = _pending.then((_) => operation());
    _pending = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }
}
