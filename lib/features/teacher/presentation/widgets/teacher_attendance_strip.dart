import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_session_phase.dart';
import 'package:study/theme/theme.dart';

/// Dải điểm danh dùng chung. [detailed] thêm số lớn và chú giải.
class TeacherAttendanceStrip extends StatelessWidget {
  const TeacherAttendanceStrip({
    super.key,
    required this.counts,
    this.detailed = false,
    this.foreground,
  });

  final TeacherAttendanceCounts counts;
  final bool detailed;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final segments = [
      (counts.present, cs.secondary, 'có mặt'),
      (counts.late, cs.tertiary, 'muộn'),
      (counts.excused, cs.primary, 'có phép'),
      (counts.absent, cs.error, 'vắng'),
    ];
    final marked = segments.where((segment) => segment.$1 > 0).toList();
    final progress = '${counts.marked}/${counts.total}';
    final text = foreground ?? cs.onSurface;
    final animate = !MediaQuery.disableAnimationsOf(context);
    final bar = ClipRRect(
      borderRadius: AppRadius.borderFull,
      child: ColoredBox(
        color: cs.surfaceContainerHighest,
        child: SizedBox(
          height: detailed ? 10 : 6,
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                for (final (count, color, _) in segments)
                  AnimatedContainer(
                    duration: Duration(milliseconds: animate ? 200 : 0),
                    width: counts.total == 0
                        ? 0
                        : box.maxWidth * count / counts.total,
                    color: color,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    final legend = [
      for (final (count, _, label) in marked) '$count $label',
      if (counts.missing > 0) '${counts.missing} chưa đánh dấu',
    ].join(' · ');

    return Semantics(
      container: true,
      label: 'Điểm danh $progress. $legend',
      child: ExcludeSemantics(
        child: detailed
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: AppSpacing.md,
                    children: [
                      Text(
                        progress,
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: text,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        counts.complete
                            ? 'Đã điểm danh đủ'
                            : 'Còn ${counts.missing} bạn',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: text,
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.vGap8,
                  bar,
                  AppSpacing.vGap8,
                  Text(
                    legend,
                    style: theme.textTheme.bodySmall?.copyWith(color: text),
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(child: bar),
                  AppSpacing.hGap12,
                  Text(
                    progress,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: text,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
