import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class SettingItem {
  const SettingItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.showDivider = true,
    this.key,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool showDivider;

  /// Key gắn vào [SettingsTile] để test tìm dòng.
  final Key? key;
}

/// Tiêu đề nhóm dòng (Tài khoản, Cộng đồng, Chung…), có thể kèm action phải.
class SettingsGroupTitle extends StatelessWidget {
  const SettingsGroupTitle(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: tt.titleSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Nhóm dòng trên một bề mặt chung, viền mảnh, kẻ mảnh giữa các dòng.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    super.key,
    required this.children,
    this.title,
    this.titleTrailing,
    this.indent = AppSpacing.lg,
  });

  final List<Widget> children;
  final String? title;
  final Widget? titleTrailing;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.lg);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) SettingsGroupTitle(title!, trailing: titleTrailing),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: cs.outlineVariant),
          ),
          child: AppRowGroup(indent: indent, children: children),
        ),
      ],
    );
  }
}

class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.items, this.title});

  final List<SettingItem> items;

  /// Tiêu đề nhóm (tuỳ chọn).
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: SettingsGroup(
        title: title,
        children: [
          for (final item in items)
            SettingsTile(
              key: item.key,
              icon: item.icon,
              iconColor: item.iconColor,
              title: item.title,
              subtitle: item.subtitle,
              onTap: item.onTap,
              showDivider: item.showDivider,
            ),
        ],
      ),
    );
  }
}

/// Một dòng cài đặt: icon trong ô nhạt, tiêu đề, phụ đề, chevron.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.showDivider = true,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Giữ cho tương thích; đường kẻ giữa các dòng do [SettingsGroup] vẽ.
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return AppListRow(
      title: title,
      subtitle: subtitle,
      onTap: onTap,
      leading: AppIconBadge(
        icon,
        color: iconColor,
        background: iconColor.withValues(alpha: 0.12),
      ),
    );
  }
}
