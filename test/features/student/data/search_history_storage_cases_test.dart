// T1 — SearchHistoryStorage: lịch sử tìm kiếm theo user (UT, SharedPreferences mock).
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/features/student/data/search_history_storage.dart';

void main() {
  group('SearchHistoryStorage', () {
    late SharedPreferences prefs;
    late SearchHistoryStorage storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      storage = SearchHistoryStorage(prefs);
    });

    test('should return empty and never write for signed-out user', () async {
      expect((await storage.load(null)).valueOrNull, isEmpty);
      expect((await storage.save(null, ['toán'])).isSuccess, isTrue);
      expect(prefs.getKeys(), isEmpty);
    });

    test('should keep only the newest 10 entries', () async {
      final many = List.generate(1000, (i) => 'từ khoá $i');
      await storage.save('u-a', many);

      final loaded = (await storage.load('u-a')).valueOrNull!;
      expect(loaded, hasLength(SearchHistoryStorage.maxItems));
      expect(loaded.first, 'từ khoá 0');
    });

    test('should isolate history between accounts on same device', () async {
      await storage.save('u-a', ['toán 12']);
      await storage.save('u-b', ['hoá 10']);

      expect((await storage.load('u-a')).valueOrNull, ['toán 12']);
      expect((await storage.load('u-b')).valueOrNull, ['hoá 10']);
    });

    test('should not collide when user id contains separators', () async {
      await storage.save('a_b', ['x']);
      await storage.save('a', ['y']);
      await storage.save('a/b?c', ['z']);

      expect((await storage.load('a_b')).valueOrNull, ['x']);
      expect((await storage.load('a')).valueOrNull, ['y']);
      expect((await storage.load('a/b?c')).valueOrNull, ['z']);
    });

    test('should keep unicode, emoji and html text verbatim', () async {
      const items = ['Tiếng Việt có dấu', '🚀 rocket', '<script>alert(1)</script>'];
      await storage.save('u-a', items);

      expect((await storage.load('u-a')).valueOrNull, items);
    });

    test('should remove the key when saving an empty list', () async {
      await storage.save('u-a', ['x']);
      await storage.save('u-a', []);

      expect(prefs.getKeys(), isEmpty);
    });

    test('clearAll should only remove search history keys', () async {
      await prefs.setString('app_locale', 'en');
      await storage.save('u-a', ['x']);
      await storage.save('u-b', ['y']);

      await SearchHistoryStorage.clearAll(prefs);

      expect(prefs.getKeys(), {'app_locale'});
    });
  });
}
