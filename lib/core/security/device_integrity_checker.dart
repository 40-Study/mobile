import 'package:flutter/foundation.dart';
import 'package:jailbreak_root_detection/jailbreak_root_detection.dart';

/// Bật kiểm root/jailbreak ngoài bản release cho QA:
/// `--dart-define=DEVICE_INTEGRITY_CHECK=true`.
const bool kDeviceIntegrityCheckForced = bool.fromEnvironment(
  'DEVICE_INTEGRITY_CHECK',
);

/// Chỉ kiểm ở bản release (hoặc khi QA bật cờ). Debug/profile và
/// `flutter test` không gọi plugin.
const bool kDeviceIntegrityCheckEnabled =
    kReleaseMode || kDeviceIntegrityCheckForced;

/// Device integrity (MASVS-RESILIENCE-1): phát hiện thiết bị root/jailbreak.
///
/// Chỉ là tín hiệu phía client để cảnh báo người dùng, dễ bị bypass (Frida,
/// Magisk DenyList...). Không dùng để thay cho kiểm quyền phía server.
abstract interface class DeviceIntegrityChecker {
  /// `true` khi thiết bị có dấu hiệu bị root/jailbreak hoặc có công cụ hook.
  Future<bool> isCompromised();
}

/// Impl dùng plugin `jailbreak_root_detection` (RootBeer + Magisk/Frida check
/// trên Android, IOSSecuritySuite trên iOS).
class PluginDeviceIntegrityChecker implements DeviceIntegrityChecker {
  PluginDeviceIntegrityChecker({
    @visibleForTesting Future<List<JailbreakIssue>> Function()? readIssues,
  }) : _readIssues =
           readIssues ?? (() => JailbreakRootDetection.instance.checkForIssues);

  final Future<List<JailbreakIssue>> Function() _readIssues;

  /// Chỉ các dấu hiệu root/jailbreak/hook. Bỏ qua proxy, debugger, developer
  /// options, emulator, external storage vì người dùng thường cũng có → báo
  /// nhầm nhiều.
  /// `unknown`: Android trả `magiskFound` nhưng enum của plugin chưa có giá
  /// trị này nên map thành `unknown`.
  @visibleForTesting
  static const compromisedIssues = <JailbreakIssue>{
    JailbreakIssue.jailbreak,
    JailbreakIssue.fridaFound,
    JailbreakIssue.cydiaFound,
    JailbreakIssue.reverseEngineered,
    JailbreakIssue.unknown,
  };

  @override
  Future<bool> isCompromised() async {
    final issues = await _readIssues();
    return issues.any(compromisedIssues.contains);
  }
}
