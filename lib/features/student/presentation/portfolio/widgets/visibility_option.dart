import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

class VisibilityOption extends StatelessWidget {
  const VisibilityOption({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isSelected ? cs.primaryContainer : cs.surfaceContainerHigh,
          borderRadius: AppRadius.borderSm,
        ),
        child: Icon(
          icon,
          color: isSelected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
          size: 22,
        ),
      ),
      title: Text(title, style: tt.titleSmall),
      subtitle: Text(
        subtitle,
        style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
      ),
      trailing: isSelected
          ? Icon(Icons.check_rounded, color: cs.primary)
          : null,
    );
  }
}
