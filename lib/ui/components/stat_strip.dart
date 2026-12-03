import 'package:flutter/material.dart';

import '../../theme/theme.dart';

class AppStat {
  const AppStat({required this.value, required this.label, this.color});

  final String value;
  final String label;
  final Color? color;
}

/// Dải số liệu nằm ngang, ngăn bằng vạch dọc; không đóng khung.
class AppStatStrip extends StatelessWidget {
  const AppStatStrip({super.key, required this.stats});

  final List<AppStat> stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return IntrinsicHeight(
      child: Row(
        children: [
          for (var i = 0; i < stats.length; i++) ...[
            if (i > 0)
              VerticalDivider(
                width: AppSpacing.lg + 1,
                thickness: 1,
                color: scheme.outlineVariant,
              ),
            Expanded(
              child: Semantics(
                label: '${stats[i].label}: ${stats[i].value}',
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        stats[i].value,
                        style: text.headlineSmall?.copyWith(
                          color: stats[i].color,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      stats[i].label,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
