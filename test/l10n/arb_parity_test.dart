import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/l10n/app_localizations.dart';

// Giống nhau ở cả 2 ngôn ngữ là đúng (từ mượn, địa chỉ email)
const _sameInBothLocales = <String>{
  // Tên riêng / từ mượn chung (brand, Email, Hotline, Streak...)
  'appTitle',
  'emailLabel',
  'helpEmail',
  'helpHotline',
  'onboardingAiEngine',
  'portfolio',
  'settingsLanguageEnglish',
  'streak',
  'websiteLabel',
  'studentLessonContentTypeVideo',
  'studentHelpEmailAddress',
  // Từ mượn / thuật ngữ kỹ thuật giữ nguyên trên UI tiếng Việt
  'studentScheduleTypeVideo',
  'teacherContentLivestream',
  'teacherReminderEventLivestream',
  'teacherContentVideo',
  'teacherLiveTabVideo',
  'teacherStatsTabVideo',
  'teacherSubmissionSummary',
  'teacherTestcaseFieldInput',
  'teacherTestcaseInputOutput',
  'teacherTestcaseTitle',
  // Nguồn buổi học, nhãn Input/Output và tên verdict chuẩn của máy chấm
  'parentEvalSourceLive',
  'parentEvalSourceVideo',
  'studentEvalSourceLive',
  'studentEvalSourceVideo',
  'studentCodeInput',
  'studentCodeOutput',
  'studentCodeVerdictAccepted',
  'studentCodeVerdictCompilationError',
  'studentCodeVerdictMemoryLimit',
  'studentCodeVerdictRuntimeError',
  'studentCodeVerdictTimeLimit',
  'studentCodeVerdictWrongAnswer',
};

// Prefixes added by the parity work; both locales must have them.
// Prefix của đợt parity, bắt buộc có đủ hai ngôn ngữ.
const _parityPrefixes = [
  'parent',
  'student',
  'auth',
  'teacher',
  'errorNetwork',
];

final _vietnameseChars = RegExp(
  '[ăâđêôơưàáảãạằắẳẵặầấẩẫậèéẻẽẹềếểễệìíỉĩịòóỏõọồốổỗộờớởỡợ'
  'ùúủũụừứửữựỳýỷỹỵ]',
  caseSensitive: false,
);

Map<String, Object?> _readArb(String locale) =>
    jsonDecode(File('lib/l10n/intl_$locale.arb').readAsStringSync())
        as Map<String, Object?>;

Set<String> _messageKeys(Map<String, Object?> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

// Top-level ICU argument names, e.g. {count, plural, ...} -> count.
// Tên tham số ICU cấp ngoài cùng.
Set<String> _placeholders(String message) {
  final names = <String>{};
  var depth = 0;
  for (var i = 0; i < message.length; i++) {
    final c = message[i];
    if (c == '{') {
      if (depth == 0 || _isArgumentStart(message, i)) {
        final match = RegExp(
          r'\{\s*([A-Za-z_]\w*)\s*[,}]',
        ).matchAsPrefix(message, i);
        if (match != null) names.add(match.group(1)!);
      }
      depth++;
    } else if (c == '}') {
      depth--;
    }
  }
  return names;
}

// Nested "{count}" inside a plural branch is also an argument.
// "{count}" lồng trong nhánh plural cũng là tham số.
bool _isArgumentStart(String message, int i) =>
    RegExp(r'\{\s*[A-Za-z_]\w*\s*\}').matchAsPrefix(message, i) != null;

void main() {
  final en = _readArb('en');
  final vi = _readArb('vi');
  final enKeys = _messageKeys(en);
  final viKeys = _messageKeys(vi);

  group('ARB parity', () {
    test('vi should not have keys missing from the en template', () {
      expect(viKeys.difference(enKeys), isEmpty);
    });

    test('every en key should have a vi translation', () {
      final missing = enKeys.difference(viKeys).toList()..sort();
      expect(missing, isEmpty, reason: 'Add these keys to intl_vi.arb');
    });

    // Template locales (de/pt/uk) were removed; only en + vi ship.
    // Chỉ còn en + vi, không để lại arb của template cũ.
    test('only en and vi arb files should exist', () {
      final locales =
          Directory('lib/l10n')
              .listSync()
              .map((f) => f.uri.pathSegments.last)
              .where((name) => name.endsWith('.arb'))
              .toList()
            ..sort();
      expect(locales, ['intl_en.arb', 'intl_vi.arb']);
    });

    test('parity keys should exist in both locales', () {
      final parityKeys = enKeys.where((k) => _parityPrefixes.any(k.startsWith));
      expect(parityKeys, isNotEmpty);
      for (final key in parityKeys) {
        expect(viKeys, contains(key), reason: key);
      }
    });

    test('vi messages should use the same arguments as en', () {
      final mismatched = <String>[];
      for (final key in enKeys.intersection(viKeys)) {
        final enValue = en[key];
        final viValue = vi[key];
        if (enValue is! String || viValue is! String) continue;
        if (!setEquals(_placeholders(enValue), _placeholders(viValue))) {
          mismatched.add(
            '$key: ${_placeholders(enValue)} vs ${_placeholders(viValue)}',
          );
        }
      }
      expect(mismatched, isEmpty);
    });

    test('en messages should not contain Vietnamese text', () {
      final leaked = enKeys
          .where((k) => _vietnameseChars.hasMatch('${en[k]}'))
          .toList();
      expect(leaked, isEmpty);
    });

    test('vi messages should not be untranslated copies of en', () {
      final copies =
          enKeys
              .intersection(viKeys)
              .where((k) => en[k] == vi[k])
              .where((k) => !_sameInBothLocales.contains(k))
              // Bỏ placeholder {x} trước khi xét: "{label} ({count})" không cần dịch
              .where(
                (k) => RegExp(
                  '[a-z]{4,}',
                ).hasMatch('${en[k]}'.replaceAll(RegExp(r'\{[^}]*\}'), '')),
              )
              .toList()
            ..sort();
      expect(copies, isEmpty, reason: 'Translate these vi messages');
    });
  });

  group('Plural and argument rendering', () {
    final enL10n = lookupAppLocalizations(const Locale('en'));
    final viL10n = lookupAppLocalizations(const Locale('vi'));

    test('parentHomeworkDaysLeft should pluralize on en', () {
      expect(enL10n.parentHomeworkDaysLeft(1), '1 day left');
      expect(enL10n.parentHomeworkDaysLeft(3), '3 days left');
      expect(viL10n.parentHomeworkDaysLeft(3), 'Còn 3 ngày');
    });

    test('parentHomeworkOverdueDays and HoursLeft should keep the count', () {
      for (final n in [1, 2, 10]) {
        expect(enL10n.parentHomeworkOverdueDays(n), contains('$n'));
        expect(viL10n.parentHomeworkOverdueDays(n), contains('$n'));
        expect(enL10n.parentHomeworkHoursLeft(n), contains('$n'));
        expect(viL10n.parentHomeworkHoursLeft(n), contains('$n'));
      }
      expect(enL10n.parentHomeworkOverdueDays(1), isNot(contains('days')));
    });
  });
}
