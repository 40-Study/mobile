import 'package:injectable/injectable.dart';
import 'package:study/core/security/device_integrity_checker.dart';

/// Kiểm root/jailbreak (chỉ dùng để cảnh báo, không chặn app).
@module
abstract class DeviceIntegrityModule {
  @lazySingleton
  DeviceIntegrityChecker provideDeviceIntegrityChecker() =>
      PluginDeviceIntegrityChecker();
}
