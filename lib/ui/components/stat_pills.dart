import 'package:flutter/material.dart';

import '../../theme/theme.dart';

class StatPillItem {
  const StatPillItem({required this.value, required this.label, this.icon});

  final String value;
  final String label;

  /// Icon nhỏ trước giá trị (vd ngọn lửa chuỗi ngày).
  final IconData? icon;
}

/// Hàng pill số liệu chạy ngang, đặt trong dải màu
/// (vd `StudentTabHeader.bottom`).
/// Màu chữ lấy từ [foreground] hoặc DefaultTextStyle của dải.
class StatPills extends StatelessWidget {
  const StatPills({
    super.key,
    required this.items,
    this.foreground,
    this.padding = AppSpacing.paddingHorizontalMd,
  });

  final List<StatPillItem> items;
  final Color? foreground;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final fg =
        foreground ??
        DefaultTextStyle.of(context).style.color ??
        Theme.of(context).colorScheme.onSurface;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) AppSpacing.hGap8,
            Semantics(
              label: '${items[i].label}: ${items[i].value}',
              excludeSemantics: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: fg.withValues(alpha: 0.14),
                  borderRadius: AppRadius.borderFull,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs + 1,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      if (items[i].icon != null) ...[
                        Icon(items[i].icon, size: AppIconSize.xs, color: fg),
                        AppSpacing.hGap4,
                      ],
                      Text(
                        items[i].value,
                        style: text.titleMedium?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                      AppSpacing.hGap4,
                      Text(
                        items[i].label,
                        style: text.labelSmall?.copyWith(color: fg),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
