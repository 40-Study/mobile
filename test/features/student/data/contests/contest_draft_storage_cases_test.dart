@Timeout(Duration(seconds: 60))
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/features/student/data/contests/contest_draft_storage.dart';
import 'package:study/features/student/data/contests/contest_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('ContestDraftStorage', () {
    late SharedPreferences prefs;
    late ContestDraftStorage storage;
    final now = DateTime.utc(2026, 11, 30);
    const key = 'student_contest_draft_v1_student-a_attempt-a';
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      storage = ContestDraftStorage(
        prefs,
        userId: () async => 'student-a',
        clock: () => now,
      );
    });
    for (final raw in [
      '{',
      'null',
      '[]',
      '{"answers":false}',
      '{"answers":{"q":null}}',
    ]) {
      test('should recover empty draft from corrupt payload $raw', () async {
        await prefs.setString(key, raw);
        expect(await storage.load('attempt-a'), isEmpty);
      });
    }
    test(
      'should filter invalid selections and omit unanswered drafts from disk',
      () async {
        await prefs.setString(
          key,
          jsonEncode({
            'answers': {
              'q': {
                's': ['o1', 3, null],
                't': false,
              },
            },
          }),
        );
        final loaded = await storage.load('attempt-a');
        expect(loaded['q']!.selected, ['o1']);
        expect(loaded['q']!.text, '');
        await storage.save('attempt-a', {
          'empty': const ContestAnswerDraft(text: '   '),
          'filled': const ContestAnswerDraft(
            text: 'Tiếng Việt 👩🏽‍💻 <script>x()</script>',
          ),
        }, deadline: now);
        final stored = jsonDecode(prefs.getString(key)!) as Map;
        expect((stored['answers'] as Map).keys, ['filled']);
        expect(
          (await storage.load('attempt-a'))['filled']!.text,
          'Tiếng Việt 👩🏽‍💻 <script>x()</script>',
        );
      },
    );
    test(
      'should retain draft exactly at retention boundary and prune after it',
      () async {
        await storage.save('attempt-a', {
          'q': const ContestAnswerDraft(text: 'x'),
        }, deadline: now.subtract(ContestDraftStorage.retention));
        await storage.pruneExpired();
        expect(prefs.containsKey(key), isTrue);
        final later = ContestDraftStorage(
          prefs,
          userId: () async => 'student-a',
          clock: () => now.add(const Duration(microseconds: 1)),
        );
        await later.pruneExpired();
        expect(prefs.containsKey(key), isFalse);
      },
    );
    test(
      'should clear all account drafts while preserving unrelated preferences',
      () async {
        await storage.save('attempt-a', {
          'q': const ContestAnswerDraft(text: 'a'),
        }, deadline: now);
        final other = ContestDraftStorage(
          prefs,
          userId: () async => 'student-b',
        );
        await other.save('attempt-b', {
          'q': const ContestAnswerDraft(text: 'b'),
        }, deadline: now);
        await prefs.setBool('dark-mode', true);
        await ContestDraftStorage.clearAll(prefs);
        expect(await storage.load('attempt-a'), isEmpty);
        expect(await other.load('attempt-b'), isEmpty);
        expect(prefs.getKeys(), {'dark-mode'});
      },
    );
    test(
      'should continue pruning expired drafts after malformed JSON',
      () async {
        await prefs.setString(key, '{');
        await storage.save('expired', {
          'q': const ContestAnswerDraft(text: 'x'),
        }, deadline: now.subtract(const Duration(days: 2)));
        await storage.pruneExpired();
        expect(await storage.load('expired'), isEmpty);
        // Nháp hỏng cũng bị xoá
        expect(prefs.getString(key), isNull);
      },
    );
  });
}
