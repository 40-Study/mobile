import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Tông màu chữ trạng thái (chỉ tô chữ + chấm, không tô nền).
enum LearningTone { success, warning, info, neutral, error }

Color learningToneColor(BuildContext context, LearningTone tone) {
  final cs = Theme.of(context).colorScheme;
  final tokens = context.tokens;
  return switch (tone) {
    LearningTone.success => tokens.success,
    LearningTone.warning => tokens.streak,
    LearningTone.info => cs.primary,
    LearningTone.neutral => cs.onSurfaceVariant,
    LearningTone.error => cs.error,
  };
}

/// Tiêu đề section phẳng kèm action phụ bên phải.
class LearningSectionHeader extends StatelessWidget {
  const LearningSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            Flexible(
              child: TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ),
        ],
      ),
    );
  }
}

/// Vạch mảnh giữa các dòng phẳng.
class LearningRowDivider extends StatelessWidget {
  const LearningRowDivider({super.key});

  @override
  Widget build(BuildContext context) => const Divider(
    height: 1,
    thickness: 0.5,
    indent: AppSpacing.lg,
    endIndent: AppSpacing.lg,
  );
}

/// Chữ trạng thái có chấm màu phía trước.
class LearningStatusText extends StatelessWidget {
  const LearningStatusText({
    super.key,
    required this.label,
    required this.tone,
    this.style,
  });

  final String label;
  final LearningTone tone;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final color = learningToneColor(context, tone);
    final base = style ?? Theme.of(context).textTheme.labelMedium;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: AppSpacing.xs + 2),
        Flexible(
          child: Text(
            label,
            style: base?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

/// Dòng chữ phụ mờ (ghi chú phạm vi, dữ liệu demo…).
class LearningMutedLine extends StatelessWidget {
  const LearningMutedLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.sm,
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

/// Hàng chip lọc cuộn ngang (một lựa chọn).
class LearningFilterChips<T> extends StatelessWidget {
  const LearningFilterChips({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.sm,
      AppSpacing.lg,
      AppSpacing.xs,
    ),
    child: Row(
      children: [
        for (final v in values) ...[
          ChoiceChip(
            label: Text(labelOf(v)),
            selected: v == selected,
            onSelected: (_) => onSelected(v),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ],
    ),
  );
}

/// Thanh tiến độ mảnh kèm nhãn % bên phải.
class LearningProgressLine extends StatelessWidget {
  const LearningProgressLine({super.key, required this.value, this.label});

  /// 0..1
  final double value;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = label ?? '${(value * 100).round()}%';
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: cs.surfaceContainerHighest,
              color: cs.primary,
              semanticsLabel: text,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
