import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/data/local_data_owner.dart';

const _key = 'local_data_owner_id';

void main() {
  group('LocalDataOwner.claim', () {
    late SharedPreferences prefs;
    late int clears;

    Future<void> claim(String id, {bool ok = true}) =>
        LocalDataOwner.claim(id, () async {
          clears++;
          return ok;
        }, prefs);

    setUp(() async {
      SharedPreferences.setMockInitialValues({_key: 'u-1'});
      prefs = await SharedPreferences.getInstance();
      clears = 0;
    });

    test('should keep the old owner when clearing fails', () async {
      await claim('u-2', ok: false);

      expect(prefs.getString(_key), 'u-1');
      expect(clears, 1);

      await claim('u-2');
      expect(prefs.getString(_key), 'u-2');
      expect(clears, 2);
    });

    test('should clear once for concurrent claims by the new user', () async {
      await Future.wait([claim('u-2'), claim('u-2')]);

      expect(clears, 1);
      expect(prefs.getString(_key), 'u-2');
    });

    test('should ignore an empty user id', () async {
      await claim('');

      expect(clears, 0);
      expect(prefs.getString(_key), 'u-1');
    });

    test('should keep running after a failing clear callback', () async {
      await expectLater(
        LocalDataOwner.claim('u-2', () async => throw Exception('io'), prefs),
        throwsException,
      );
      await claim('u-3');

      expect(prefs.getString(_key), 'u-3');
    });
  });
}
