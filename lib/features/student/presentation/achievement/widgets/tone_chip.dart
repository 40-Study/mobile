import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Sắc thái chung cho chip/huy hiệu icon ở nhóm Thành tích.
enum AchTone { primary, success, warning, error, neutral }

extension AchToneColors on AchTone {
  /// (nền, chữ/icon) theo theme hiện tại.
  ({Color bg, Color fg}) colors(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = context.tokens;
    return switch (this) {
      AchTone.primary => (bg: cs.primaryContainer, fg: cs.onPrimaryContainer),
      AchTone.success => (bg: t.successContainer, fg: t.onSuccessContainer),
      AchTone.warning => (bg: t.streakContainer, fg: t.streak),
      AchTone.error => (bg: cs.errorContainer, fg: cs.onErrorContainer),
      AchTone.neutral => (
        bg: cs.surfaceContainerHighest,
        fg: cs.onSurfaceVariant,
      ),
    };
  }
}

/// Chip nhỏ bo tròn (trạng thái, loại, hiệu lực).
class ToneChip extends StatelessWidget {
  const ToneChip({super.key, required this.label, this.tone = AchTone.neutral});

  final String label;
  final AchTone tone;

  @override
  Widget build(BuildContext context) {
    final c = tone.colors(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: AppRadius.borderFull,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: c.fg,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// Ô icon bo góc theo sắc thái (dẫn đầu dòng phẳng).
class ToneIcon extends StatelessWidget {
  const ToneIcon(
    this.icon, {
    super.key,
    this.tone = AchTone.primary,
    this.size,
  });

  final IconData icon;
  final AchTone tone;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final c = tone.colors(context);
    return AppIconBadge(
      icon,
      color: c.fg,
      background: c.bg,
      size: size ?? AppIconSize.avatar,
    );
  }
}
