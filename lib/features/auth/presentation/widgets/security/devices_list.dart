import 'package:flutter/material.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/widgets/security/device_item.dart';
import 'package:study/features/auth/presentation/widgets/security/settings_card.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class DevicesList extends StatelessWidget {
  const DevicesList({
    super.key,
    required this.devices,
    required this.isLoading,
    required this.onRefresh,
  });

  final List<DeviceModel> devices;
  final bool isLoading;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (isLoading) {
      return const SettingsCard(
        children: [
          Padding(
            padding: AppSpacing.paddingXl,
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    if (devices.isEmpty) {
      return SettingsCard(
        children: [
          Padding(
            padding: AppSpacing.paddingXl,
            child: Column(
              children: [
                Icon(Icons.devices, size: 40, color: cs.onSurfaceVariant),
                AppSpacing.vGap12,
                Text(
                  AppLocalizations.of(context)!.noDevices,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
                AppSpacing.vGap8,
                TextButton.icon(
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh),
                  label: Text(AppLocalizations.of(context)!.reload),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return SettingsCard(
      children: [
        for (var i = 0; i < devices.length; i++) ...[
          if (i > 0) const SettingsDivider(),
          DeviceItem(device: devices[i]),
        ],
      ],
    );
  }
}
