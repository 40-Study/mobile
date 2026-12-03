import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Ảnh khoá học vuông bo góc; thiếu ảnh/lỗi ảnh thì nền primaryContainer + icon.
class LearningThumb extends StatelessWidget {
  const LearningThumb({
    super.key,
    this.url,
    this.size = 52,
    this.icon = Icons.auto_stories_outlined,
  });

  final String? url;
  final double size;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: cs.primaryContainer,
      child: Center(
        child: Icon(icon, color: cs.onPrimaryContainer, size: size * 0.46),
      ),
    );
    final src = url;
    final cache = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox.square(
        dimension: size,
        child: src == null || src.isEmpty
            ? placeholder
            : CachedNetworkImage(
                imageUrl: src,
                fit: BoxFit.cover,
                memCacheWidth: cache,
                placeholder: (_, _) => placeholder,
                errorWidget: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}

/// Thanh tiến độ mảnh + nhãn bên phải (vd "46%", "Hoàn thành").
class LearningProgressLine extends StatelessWidget {
  const LearningProgressLine({
    super.key,
    required this.percent,
    required this.label,
    this.done = false,
  });

  /// 0..100
  final double percent;
  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final color = done ? context.tokens.success : cs.primary;
    // Cap label width để không tràn ở màn hẹp + chữ lớn
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          Expanded(
            child: AppProgressBar(
              value: percent / 100,
              height: AppSpacing.sm - 2,
              color: color,
            ),
          ),
          AppSpacing.hGap8,
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.5),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.labelMedium?.copyWith(
                color: done ? color : cs.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip lọc dạng viền; chọn thì nền đậm (onSurface).
class LearningFilterPill extends StatelessWidget {
  const LearningFilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final duration = AppMotion.of(context, AppMotion.fast);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderFull,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.xxxl),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: duration,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md + 1,
                vertical: AppSpacing.xs + 2,
              ),
              decoration: BoxDecoration(
                color: selected ? cs.onSurface : Colors.transparent,
                borderRadius: AppRadius.borderFull,
                border: Border.all(
                  color: selected ? cs.onSurface : cs.outline,
                  width: 1.5,
                ),
              ),
              child: Text(
                label,
                maxLines: 1,
                style: tt.labelLarge?.copyWith(
                  color: selected ? cs.surface : cs.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hàng chip lọc cuộn ngang.
class LearningFilterPillRow extends StatelessWidget {
  const LearningFilterPillRow({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm - 1),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Ô tìm kiếm viền, focus thì viền primary.
class LearningSearchField extends StatelessWidget {
  const LearningSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onClear,
    required this.showClear,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool showClear;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final localizations = MaterialLocalizations.of(context);
    OutlineInputBorder border(Color color, [double width = 1.5]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: tt.bodyMedium?.copyWith(color: cs.onSurface),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: cs.surfaceContainerLowest,
        hintText: hint,
        hintMaxLines: 1,
        hintStyle: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        prefixIcon: Icon(Icons.search_rounded, color: cs.onSurfaceVariant),
        suffixIcon: showClear
            ? IconButton(
                tooltip: localizations.deleteButtonTooltip,
                icon: Icon(Icons.close_rounded, color: cs.onSurfaceVariant),
                onPressed: onClear,
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: border(cs.outline),
        enabledBorder: border(cs.outlineVariant),
        focusedBorder: border(cs.primary, 2),
      ),
    );
  }
}

/// Dòng "N khoá học · ↕ Sắp xếp ▾" trên danh sách.
class LearningSortBar<T> extends StatelessWidget {
  const LearningSortBar({
    super.key,
    required this.countLabel,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onSelected,
  });

  final String countLabel;
  final T value;
  final List<T> options;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: Text(
              countLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          AppSpacing.hGap8,
          Flexible(
            flex: 2,
            child: PopupMenuButton<T>(
              initialValue: value,
              onSelected: onSelected,
              tooltip: labelOf(value),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              itemBuilder: (context) => [
                for (final opt in options)
                  PopupMenuItem<T>(
                    value: opt,
                    child: Text(
                      labelOf(opt),
                      style: tt.bodyMedium?.copyWith(
                        fontWeight: opt == value
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: opt == value ? cs.primary : cs.onSurface,
                      ),
                    ),
                  ),
              ],
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSpacing.xxxl),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(Icons.sort_rounded, size: 18, color: cs.onSurface),
                    AppSpacing.hGap4,
                    Flexible(
                      child: Text(
                        labelOf(value),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.labelLarge?.copyWith(
                          color: cs.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: cs.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip nhỏ bo tròn dạng nhãn (Miễn phí, Hoàn thành, trình độ).
class LearningTag extends StatelessWidget {
  const LearningTag({
    super.key,
    required this.label,
    this.tone = LearningTagTone.primary,
  });

  final String label;
  final LearningTagTone tone;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final tt = Theme.of(context).textTheme;
    final (bg, fg) = switch (tone) {
      LearningTagTone.primary => (cs.primaryContainer, cs.onPrimaryContainer),
      LearningTagTone.success => (
        tokens.successContainer,
        tokens.onSuccessContainer,
      ),
      LearningTagTone.neutral => (
        cs.surfaceContainerHighest,
        cs.onSurfaceVariant,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.borderFull),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 2,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tt.labelSmall?.copyWith(
            color: fg,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

enum LearningTagTone { primary, success, neutral }

/// Vạch kẻ mảnh giữa các dòng phẳng.
class LearningRowDivider extends StatelessWidget {
  const LearningRowDivider({super.key, this.indent = AppSpacing.lg});

  final double indent;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: indent,
      endIndent: AppSpacing.lg,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

/// Khung skeleton danh sách dòng phẳng (ảnh + 2 dòng chữ).
class LearningRowsSkeleton extends StatelessWidget {
  const LearningRowsSkeleton({super.key, this.count = 5});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < count; i++)
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm + 2,
            ),
            child: Row(
              children: [
                AppSkeleton(width: 52, height: 52, radius: AppRadius.md),
                AppSpacing.hGap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppSkeleton(height: 14),
                      AppSpacing.vGap8,
                      FractionallySizedBox(
                        widthFactor: 0.6,
                        child: AppSkeleton(height: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
