import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// MASVS-STORAGE-2: app data (tokens, quiz results) must not leave the device
// through Android backup or device transfer.
// Dữ liệu app không được ra khỏi máy qua backup hay chuyển thiết bị.
const _manifestPath = 'android/app/src/main/AndroidManifest.xml';
const _rulesPath = 'android/app/src/main/res/xml/data_extraction_rules.xml';

const _allDomains = [
  'root',
  'file',
  'database',
  'sharedpref',
  'external',
  'device_root',
  'device_file',
  'device_database',
  'device_sharedpref',
];

String _applicationTag(String manifest) {
  final match = RegExp(
    r'<application\b[^>]*>',
    dotAll: true,
  ).firstMatch(manifest);
  expect(match, isNotNull, reason: 'Manifest has no <application> tag');
  return match!.group(0)!;
}

String? _attribute(String tag, String name) =>
    RegExp('android:$name\\s*=\\s*"([^"]*)"').firstMatch(tag)?.group(1);

String _section(String rules, String name) {
  final match = RegExp('<$name>(.*?)</$name>', dotAll: true).firstMatch(rules);
  expect(match, isNotNull, reason: 'Missing <$name> section');
  return match!.group(1)!;
}

Set<String> _excludedDomains(String section) => RegExp(
  r'<exclude\s+domain="([^"]+)"\s+path="\."\s*/>',
).allMatches(section).map((m) => m.group(1)!).toSet();

void main() {
  group('Android backup hardening', () {
    late String application;
    late String rules;

    setUpAll(() {
      application = _applicationTag(File(_manifestPath).readAsStringSync());
      rules = File(_rulesPath).readAsStringSync();
    });

    test('should disable legacy backup on Android 11 and lower', () {
      expect(_attribute(application, 'allowBackup'), 'false');
      expect(_attribute(application, 'fullBackupContent'), 'false');
    });

    test('should point Android 12+ to the data extraction rules', () {
      expect(
        _attribute(application, 'dataExtractionRules'),
        '@xml/data_extraction_rules',
      );
    });

    for (final section in ['cloud-backup', 'device-transfer']) {
      test('$section should exclude every storage domain', () {
        expect(
          _excludedDomains(_section(rules, section)),
          containsAll(_allDomains),
        );
      });

      test('$section should not include anything back', () {
        expect(_section(rules, section), isNot(contains('<include')));
      });
    }
  });
}
