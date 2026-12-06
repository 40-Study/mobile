import 'package:study/core/security/device_integrity_checker.dart';

/// Fake cho test: không gọi plugin native.
class FakeDeviceIntegrityChecker implements DeviceIntegrityChecker {
  FakeDeviceIntegrityChecker({this.compromised = false, this.error});

  final bool compromised;

  /// Khác null → `isCompromised` ném lỗi này.
  final Exception? error;

  int calls = 0;

  @override
  Future<bool> isCompromised() async {
    calls++;
    final error = this.error;
    if (error != null) throw error;
    return compromised;
  }
}
