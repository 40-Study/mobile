import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/data/daily_goals_storage.dart';

void main() {
  group('DailyGoalsStorage', () {
    final day = DateTime(2026, 12, 1);
    final storage = DailyGoalsStorage.instance;
    setUp(() async => storage.clear());
    tearDown(storage.clear);
    Future<SharedPreferences> init(Object? raw) async {
      SharedPreferences.setMockInitialValues({'daily_goals': ?raw});
      final prefs = await SharedPreferences.getInstance();
      await storage.init(prefs);
      return prefs;
    }

    for (final count in [0, 1, 1001]) {
      test(
        'should reload $count persisted goals with Unicode and progress',
        () async {
          final now = DateTime.now();
          final key = '${now.year}-${now.month}-${now.day}';
          final prefs = await init(
            jsonEncode({
              key: [
                for (var i = 0; i < count; i++)
                  {
                    'id': 'g$i',
                    'title': 'Tiếng Việt 🎓 <script> $i',
                    'category': 'Ôn tập',
                    'isCompleted': i.isEven,
                  },
              ],
            }),
          );
          expect(storage.getGoals(now), hasLength(count));
          expect(storage.getTodayProgress(), ((count / 2).ceil(), count));
          if (count > 0) {
            storage.toggleGoal(now, 'g0');
            expect(storage.getGoals(now).first.isCompleted, isFalse);
            final persisted =
                jsonDecode(prefs.getString('daily_goals')!) as Map;
            expect((persisted[key] as List).first['isCompleted'], isFalse);
          }
        },
      );
    }
    test(
      'should isolate dates and persist deletion without changing another day',
      () async {
        final prefs = await init(
          jsonEncode({
            '2026-12-1': [
              {'id': 'a', 'title': 'A'},
            ],
            '2026-12-2': [
              {'id': 'b', 'title': 'B'},
            ],
          }),
        );
        storage.toggleGoal(day, 'missing');
        expect(storage.getGoals(day).single.isCompleted, isFalse);
        storage.deleteGoal(day, 'a');
        expect(storage.getGoals(day), isEmpty);
        expect(storage.getGoals(DateTime(2026, 12, 2)).single.title, 'B');
        expect(
          jsonDecode(prefs.getString('daily_goals')!)['2026-12-1'],
          isEmpty,
        );
      },
    );
    for (final raw in ['{invalid-json', '[]', '{"2026-12-1":[{"id":4}]}']) {
      test(
        'should handle corrupt stored goals $raw without crashing',
        () async {
          await init(raw);
          expect(storage.getGoals(day), isEmpty);
          expect(storage.getTodayProgress(), (0, 0));
        },
      );
    }
  });
}
