import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Thẻ nổi bật duy nhất của Home (live / buổi kế tiếp / học tiếp).
class HomeHeroCard extends StatelessWidget {
  const HomeHeroCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.borderLg,
        side: BorderSide(color: cs.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: AppSpacing.paddingLg, child: child),
      ),
    );
  }
}

/// Đầu thẻ nổi bật: badge icon + eyebrow + tiêu đề + dòng phụ.
class HomeHeroHeading extends StatelessWidget {
  const HomeHeroHeading({
    super.key,
    required this.icon,
    required this.color,
    required this.eyebrow,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String eyebrow;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: AppIconSize.avatar + AppSpacing.xs,
          height: AppIconSize.avatar + AppSpacing.xs,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: AppRadius.borderMd,
          ),
          child: Icon(icon, color: color, size: AppIconSize.lg),
        ),
        AppSpacing.hGap12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tt.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
