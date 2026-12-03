import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';

/// Khoảng cách ngang chuẩn của khối mục phụ huynh.
const double kParentSectionHPadding = 18;

/// Tiêu đề mục phụ huynh (v7): Nunito 900 17 onSurface (không viết hoa),
/// padding 14/18/6; link phải 12.5/700 màu primary.
///
/// [padding] mặc định đã gồm lề ngang 18; đặt trong [ParentSection] thì
/// lề ngang do khối lo.
class ParentSectionHeader extends StatelessWidget {
  const ParentSectionHeader(
    this.title, {
    super.key,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(
      kParentSectionHPadding,
      14,
      kParentSectionHPadding,
      6,
    ),
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: tt.titleMedium?.copyWith(
                  color: cs.onSurface,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
            ),
          ),
          // Không bọc Flexible: chia flex 1:1 với title đẩy link ra giữa
          if (actionLabel != null && onAction != null)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.45,
              ),
              child: TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: cs.primary,
                  minimumSize: Size.zero,
                  padding: const EdgeInsetsDirectional.only(
                    start: AppSpacing.sm,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: tt.labelLarge?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(
                  actionLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Khối mục (psec): padding 10/18/4, [ParentSectionHeader] + các dòng phẳng.
/// [title] null → chỉ có thân.
class ParentSection extends StatelessWidget {
  const ParentSection({
    super.key,
    this.title,
    required this.children,
    this.actionLabel,
    this.onAction,
  });

  final String? title;
  final List<Widget> children;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        kParentSectionHPadding,
        10,
        kParentSectionHPadding,
        4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            ParentSectionHeader(
              title!,
              actionLabel: actionLabel,
              onAction: onAction,
              padding: const EdgeInsets.only(top: 14, bottom: 6),
            ),
          ...children,
        ],
      ),
    );
  }
}
