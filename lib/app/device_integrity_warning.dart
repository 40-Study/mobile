import 'package:flutter/material.dart';
import 'package:study/core/logger/app_logger.dart';
import 'package:study/core/security/device_integrity_checker.dart';
import 'package:study/l10n/app_localizations.dart';

/// Cảnh báo thiết bị root/jailbreak: kiểm tối đa 1 lần mỗi phiên, phát hiện thì
/// hiện dialog giải thích rủi ro. Không chặn dùng app; lỗi khi kiểm coi như
/// không phát hiện.
class DeviceIntegrityWarning {
  DeviceIntegrityWarning({
    required this.navigatorKey,
    required this.checker,
    this.enabled = kDeviceIntegrityCheckEnabled,
  });

  final GlobalKey<NavigatorState> navigatorKey;

  /// `null` khi DI chưa đăng ký (vd test) → bỏ qua.
  final DeviceIntegrityChecker? checker;
  final bool enabled;

  bool _started = false;

  /// Gọi khi app đã điều hướng tới màn đầu tiên (Init xong).
  Future<void> checkAndWarn() async {
    final checker = this.checker;
    if (_started || !enabled || checker == null) return;
    _started = true;

    final bool compromised;
    try {
      compromised = await checker.isCompromised();
    } catch (e) {
      AppLogger.w('[INTEGRITY] check failed, treat as not compromised', e);
      return;
    }
    if (!compromised) return;

    // Chờ frame điều hướng xong để dialog nằm trên màn đầu tiên
    await WidgetsBinding.instance.endOfFrame;
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.gpp_maybe_outlined),
        title: Text(l10n.deviceIntegrityWarningTitle),
        content: Text(l10n.deviceIntegrityWarningMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.deviceIntegrityWarningAcknowledge),
          ),
        ],
      ),
    );
  }
}
