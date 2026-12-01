import 'package:flutter/material.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class DeviceItem extends StatelessWidget {
  const DeviceItem({super.key, required this.device});

  final DeviceModel device;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: AppSpacing.paddingLg,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: device.isCurrent
                  ? cs.primaryContainer
                  : cs.surfaceContainerHighest,
              borderRadius: AppRadius.borderMd,
            ),
            child: Icon(
              _getDeviceIcon(device.os ?? ''),
              color: device.isCurrent ? cs.primary : cs.onSurfaceVariant,
            ),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        device.deviceName ??
                            AppLocalizations.of(context)!.unknownDevice,
                        style: tt.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (device.isCurrent) ...[
                      AppSpacing.hGap8,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primary,
                          borderRadius: AppRadius.borderSm,
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.thisDevice,
                          style: tt.labelSmall?.copyWith(color: Colors.white),
                        ),
                      ),
                    ],
                  ],
                ),
                AppSpacing.vGap4,
                Text(
                  _buildDeviceInfo(l10n),
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getDeviceIcon(String os) {
    final osLower = os.toLowerCase();
    if (osLower.contains('ios') || osLower.contains('iphone')) {
      return Icons.phone_iphone;
    }
    if (osLower.contains('android')) {
      return Icons.phone_android;
    }
    if (osLower.contains('windows')) {
      return Icons.desktop_windows;
    }
    if (osLower.contains('mac')) {
      return Icons.laptop_mac;
    }
    if (osLower.contains('ipad')) {
      return Icons.tablet_mac;
    }
    return Icons.devices;
  }

  String _buildDeviceInfo(AppLocalizations l10n) {
    final parts = <String>[];
    if (device.os != null && device.os!.isNotEmpty) {
      parts.add(device.os!);
    }
    if (device.loggedInAt != null) {
      parts.add(_formatTime(l10n, device.loggedInAt!));
    }
    return parts.isNotEmpty ? parts.join(' • ') : l10n.authDeviceNoInfo;
  }

  String _formatTime(AppLocalizations l10n, String dateStr) {
    final date = DateTime.tryParse(dateStr);
    if (date == null) return '';

    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return l10n.authDeviceJustNow;
    if (diff.inHours < 1) return l10n.authDeviceMinutesAgo(diff.inMinutes);
    if (diff.inDays < 1) return l10n.authDeviceHoursAgo(diff.inHours);
    if (diff.inDays == 1) return l10n.authDeviceYesterday;
    if (diff.inDays < 7) return l10n.authDeviceDaysAgo(diff.inDays);

    return '${date.day}/${date.month}/${date.year}';
  }
}
