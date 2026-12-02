import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Nhóm dòng trên bề mặt chung, viền mảnh.
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.lg);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: cs.outlineVariant),
      ),
      // Material để ink splash của ListTile không bị nền che
      child: Material(
        color: cs.surfaceContainerLowest,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }
}

/// Kẻ mảnh giữa các dòng trong [SettingsCard], thụt theo icon.
class SettingsDivider extends StatelessWidget {
  const SettingsDivider({super.key});

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: AppSpacing.lg + 40 + AppSpacing.lg,
    color: Theme.of(context).colorScheme.outlineVariant,
  );
}
