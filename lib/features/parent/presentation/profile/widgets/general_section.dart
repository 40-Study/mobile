import 'package:flutter/material.dart';
import 'package:study/features/parent/presentation/profile/widgets/settings_section.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class GeneralSection extends StatelessWidget {
  const GeneralSection({
    super.key,
    required this.onSettingsTap,
    required this.onHelpTap,
    required this.onAboutTap,
  });

  final VoidCallback onSettingsTap;
  final VoidCallback onHelpTap;
  final VoidCallback onAboutTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: SettingsGroup(
        title: l10n.general,
        children: [
          GeneralTile(
            icon: Icons.settings_outlined,
            iconColor: cs.onSurfaceVariant,
            title: l10n.settingsTitle,
            value: l10n.appearanceTitle,
            onTap: onSettingsTap,
          ),
          GeneralTile(
            icon: Icons.help_outline_rounded,
            iconColor: cs.onSurfaceVariant,
            title: l10n.helpCenter,
            value: l10n.faqAndSupport,
            onTap: onHelpTap,
          ),
          GeneralTile(
            icon: Icons.info_outline_rounded,
            iconColor: cs.onSurfaceVariant,
            title: l10n.aboutSettingsItem,
            value: '40Study',
            onTap: onAboutTap,
            showDivider: false,
          ),
        ],
      ),
    );
  }
}

class GeneralTile extends StatelessWidget {
  const GeneralTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.onTap,
    this.showDivider = true,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final VoidCallback onTap;

  /// Giữ cho tương thích; kẻ giữa dòng do [SettingsGroup] vẽ.
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppListRow(
      title: title,
      subtitle: value,
      onTap: onTap,
      leading: AppIconBadge(
        icon,
        color: iconColor,
        background: cs.surfaceContainerHighest,
      ),
    );
  }
}
