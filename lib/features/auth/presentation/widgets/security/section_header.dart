import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Tiêu đề nhóm dòng, có thể kèm action phải (vd Đăng xuất tất cả).
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});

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
          // Expanded để header xuống dòng khi màn hẹp / text scale lớn
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: tt.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: cs.onSurfaceVariant,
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
