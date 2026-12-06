import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/bloc/locale/locale_cubit.dart';
import 'package:study/data/locale_storage.dart';

Future<SharedPreferencesLocaleStorage> _storage([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferencesLocaleStorage(await SharedPreferences.getInstance());
}

void main() {
  group('LocaleCubit', () {
    test('should follow device language when nothing is saved', () async {
      expect(LocaleCubit(await _storage()).state, isNull);
    });

    test('should restore saved language on start', () async {
      final cubit = LocaleCubit(await _storage({'app_locale': 'en'}));
      expect(cubit.state, const Locale('en'));
    });

    test('should ignore unsupported saved language', () async {
      expect(LocaleCubit(await _storage({'app_locale': 'de'})).state, isNull);
    });

    // de/pt/uk của template cũ đã bỏ: người đã lưu thì về theo máy
    for (final code in ['de', 'pt', 'uk']) {
      test('should clear removed saved language $code', () async {
        final storage = await _storage({'app_locale': code});

        expect(LocaleCubit(storage).state, isNull);
        await Future<void>.delayed(Duration.zero);
        expect(storage.getLanguageCode(), isNull);
      });
    }

    test('should persist the picked language', () async {
      final storage = await _storage();
      final cubit = LocaleCubit(storage);

      await cubit.setLanguageCode('en');

      expect(cubit.state, const Locale('en'));
      expect(storage.getLanguageCode(), 'en');
      // App mở lại vẫn giữ ngôn ngữ đã chọn
      expect(LocaleCubit(storage).state, const Locale('en'));
    });

    test('should clear saved language when back to device language', () async {
      final storage = await _storage({'app_locale': 'vi'});
      final cubit = LocaleCubit(storage);

      await cubit.setLanguageCode(null);

      expect(cubit.state, isNull);
      expect(storage.getLanguageCode(), isNull);
    });
  });
}
