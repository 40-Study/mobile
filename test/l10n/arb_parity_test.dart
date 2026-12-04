import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/l10n/app_localizations.dart';

// Legacy template keys (sample app), not used by 40Study screens.
// Key mẫu cũ, màn 40Study không dùng nên chưa có bản tiếng Việt.
const _legacyEnglishOnlyKeys = <String>{
  'aboutSettingsItemDescription',
  'activeStatus',
  'allObjectivesCompleted',
  'apoapsis',
  'appearanceSettingsItem',
  'appearanceSettingsItemDescription',
  'article',
  'blockLabel',
  'borderRadiusButtonTitle',
  'borderSideButtonTitle',
  'coreSerial',
  'core_filter_search_hint',
  'core_filter_status_active',
  'core_filter_status_all',
  'core_filter_status_inactive',
  'core_filter_status_lost',
  'core_filter_status_unknown',
  'core_status_active',
  'core_status_inactive',
  'core_status_lost',
  'core_status_unknown',
  'coresLabel',
  'currentSpeed',
  'customers',
  'darkGoldThemeTitle',
  'darkMintThemeTitle',
  'darkThemeTitle',
  'daysFromTodayTitle',
  'daysSinceTodayTitle',
  'diameterLabel',
  'disabledButtonTitle',
  'disabledRoundedButtonTitle',
  'disabledWithIconButtonTitle',
  'dynamicColorSettingsItemDescription',
  'dynamicColorSettingsItemTitle',
  'earthDistance',
  'eccentricity',
  'emailsTitle',
  'enabledButtonTitle',
  'engineDetails',
  'errorLoadingCores',
  'experimentalThemeTitle',
  'firstLaunch',
  'firstStage',
  'flight',
  'flightNumber',
  'gridFins',
  'heightLabel',
  'iconAndPaddingButtonTitle',
  'iconButtonTitle',
  'id',
  'inclination',
  'itemDetailsTitle',
  'itemTitle',
  'itemsTitle',
  'landing',
  'landingLegs',
  'landingSuccess',
  'launch',
  'launchInformation',
  'launchMass',
  'launchSite',
  'launchVehicle',
  'launched',
  'launchedAt',
  'launchesTitle',
  'learnMore',
  'lightGoldThemeTitle',
  'lightMintThemeTitle',
  'lightThemeTitle',
  'linksResources',
  'longitude',
  'manufacturer',
  'marsDistance',
  'mass',
  'massLabel',
  'millionKm',
  'missionDetails',
  'missionFailed',
  'missionOverview',
  'missionSuccess',
  'missionSuccessful',
  'missionTimeline',
  'missionTitle',
  'missions',
  'na',
  'nationality',
  'newsScreen',
  'noCoresFound',
  'noDetails',
  'notAvailable',
  'numberLabel',
  'objectivesCompleted',
  'objectivesNotMet',
  'orbit',
  'orbitalParameters',
  'orbitalPeriod',
  'payload',
  'payloadCapacity',
  'payloadTitle',
  'periapsis',
  'pressKit',
  'propellant1Label',
  'propellant2Label',
  'recoveryShips',
  'reddit',
  'retiredStatus',
  'retry',
  'reused',
  'reuses',
  'roadsterDescription',
  'roadsterTitle',
  'rocket',
  'rocketBlock',
  'rocketDetails',
  'rocketName',
  'rocketTitle',
  'rocketType',
  'rocketsTab',
  'rocketsTitle',
  'semiMajorAxis',
  'siteIdLabel',
  'spaceXCoresTitle',
  'specifications',
  'stagesLabel',
  'staticFireTest',
  'successRate',
  'systemThemeTitle',
  'tabHome',
  'tabSettings',
  'themeTitle',
  'thrustSeaLevelLabel',
  'tons',
  'trackLive',
  'transparentButtonTitle',
  'type',
  'typeLabel',
  'unitDays',
  'unitKph',
  'unknown',
  'versionLabel',
  'watchVideo',
  'wikipedia',
};

// Giống nhau ở cả 2 ngôn ngữ là đúng (từ mượn, địa chỉ email)
const _sameInBothLocales = <String>{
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

    test('every non-legacy en key should have a vi translation', () {
      final missing =
          enKeys.difference(viKeys).difference(_legacyEnglishOnlyKeys).toList()
            ..sort();
      expect(missing, isEmpty, reason: 'Add these keys to intl_vi.arb');
    });

    test('legacy allowlist should only list keys still missing in vi', () {
      final stale = _legacyEnglishOnlyKeys.intersection(viKeys).toList()
        ..sort();
      expect(stale, isEmpty, reason: 'Remove translated keys from allowlist');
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

    test('parity vi messages should not be untranslated copies of en', () {
      final copies =
          enKeys
              .intersection(viKeys)
              .where((k) => _parityPrefixes.any(k.startsWith))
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
