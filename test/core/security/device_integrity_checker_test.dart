import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jailbreak_root_detection/jailbreak_root_detection.dart';
import 'package:study/core/security/device_integrity_checker.dart';

void main() {
  PluginDeviceIntegrityChecker checkerWith(List<JailbreakIssue> issues) =>
      PluginDeviceIntegrityChecker(readIssues: () async => issues);

  test('flutter test không phải release → mặc định tắt kiểm', () {
    expect(kDeviceIntegrityCheckForced, isFalse);
    expect(kDeviceIntegrityCheckEnabled, isFalse);
  });

  test('không có vấn đề → không bị coi là compromised', () async {
    expect(await checkerWith(const []).isCompromised(), isFalse);
  });

  for (final issue in [
    JailbreakIssue.jailbreak,
    JailbreakIssue.fridaFound,
    JailbreakIssue.cydiaFound,
    JailbreakIssue.reverseEngineered,
    // Android `magiskFound` → plugin map thành unknown
    JailbreakIssue.unknown,
  ]) {
    test('$issue → compromised', () async {
      expect(await checkerWith([issue]).isCompromised(), isTrue);
    });
  }

  test('chỉ proxy/debug/dev mode/emulator/external storage → bỏ qua', () async {
    final checker = checkerWith(const [
      JailbreakIssue.proxied,
      JailbreakIssue.debugged,
      JailbreakIssue.devMode,
      JailbreakIssue.notRealDevice,
      JailbreakIssue.onExternalStorage,
    ]);
    expect(await checker.isCompromised(), isFalse);
  });

  test('plugin ném lỗi → lỗi được ném ra cho caller xử lý', () async {
    final checker = PluginDeviceIntegrityChecker(
      readIssues: () async => throw PlatformException(code: 'x'),
    );
    expect(checker.isCompromised(), throwsA(isA<PlatformException>()));
  });
}
