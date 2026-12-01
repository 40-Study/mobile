import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';

QuizProgress _progress(String id) => QuizProgress.fromAttempts('quiz-1', [
  {
    'id': id,
    'mode': 'official',
    'percentage': 90,
    'is_passed': true,
    'completed_at': '2026-11-20T08:00:00Z',
  },
], isVerified: true);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('QuizResultStorage', () {
    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({});
    });

    test('should keep per-user caches separate on one device', () async {
      final storage = QuizResultStorage();
      await storage.saveProgress('user-a', _progress('a-pass'));

      expect(await storage.getProgress('user-b', 'quiz-1'), isNull);
      final a = await storage.getProgress('user-a', 'quiz-1');
      expect(a!.attempts.single.id, 'a-pass');
      // Cache luôn chưa xác thực → không tính hoàn thành
      expect(a.isVerified, isFalse);
      expect(a.isCompleted, isFalse);
    });

    test('should ignore save and read for empty user id', () async {
      final storage = QuizResultStorage();
      await storage.saveProgress('', _progress('x'));

      expect(await storage.getProgress('', 'quiz-1'), isNull);
      expect(await const FlutterSecureStorage().readAll(), isEmpty);
    });

    test('should delete a corrupted cache entry and return null', () async {
      FlutterSecureStorage.setMockInitialValues({
        'quiz_attempts_v3_user-a_quiz-1': '{not json',
      });
      final storage = QuizResultStorage();

      expect(await storage.getProgress('user-a', 'quiz-1'), isNull);
      expect(
        await const FlutterSecureStorage().read(
          key: 'quiz_attempts_v3_user-a_quiz-1',
        ),
        isNull,
      );
    });

    test('should not let a write queued before clear survive it', () async {
      final storage = QuizResultStorage();
      final write = storage.saveProgress('user-a', _progress('a'));
      final clear = storage.clear();
      await Future.wait([write, clear]);

      expect(await storage.getProgress('user-a', 'quiz-1'), isNull);
    });
  });
}
