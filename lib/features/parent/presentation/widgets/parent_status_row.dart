import 'package:flutter/material.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';

/// Dòng trạng thái v7: vạch trái 4dp bo 2 (màu theo [tone]) · [leading] ·
/// tiêu đề 13.5/700 + dòng phụ 11.5 · nhãn đuôi 11.5/800 cùng màu + "›".
///
/// Padding 10×18. Xếp nhiều dòng bằng [ParentStatusRows] (ngăn 1dp).
/// ```dart
/// ParentStatusRow(
///   title: 'Hình học tuần 12', subtitle: 'Hạn 30/11',
///   tone: ParentTone.danger, trailingLabel: 'Quá hạn', onTap: open,
/// )
/// ParentStatusRow(leading: const ParentTimeCell(start: '19:00', end: '20:30'),
///   title: 'Toán 9A', subtitle: 'Phòng 203', tone: ParentTone.info)
/// ```
class ParentStatusRow extends StatelessWidget {
  const ParentStatusRow({
    super.key,
    required this.title,
    this.subtitle,
    this.tone = ParentTone.neutral,
    this.trailingLabel,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final ParentTone tone;

  /// Nhãn ngắn bên phải (vd "Quá hạn"); có [onTap] thì thêm "›".
  final String? trailingLabel;

  /// Cột trước chữ (vd [ParentTimeCell]).
  final Widget? leading;

  /// Đuôi tuỳ biến (vd số tiền + nút "Thanh toán hộ"); có thì vẽ thay
  /// [trailingLabel] và "›".
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final custom = this.trailing;
    final trailing = trailingLabel == null
        ? (onTap != null ? '›' : null)
        : (onTap != null ? '$trailingLabel ›' : trailingLabel);
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: kParentSectionHPadding,
        vertical: 10,
      ),
      // Vạch kéo hết chiều cao nội dung dòng
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              key: const Key('parent_status_row_bar'),
              width: 4,
              decoration: BoxDecoration(
                color: tone.barColor(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            if (leading != null) ...[
              Center(child: leading),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodyMedium?.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodySmall?.copyWith(
                        fontSize: 11.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (custom != null) ...[
              const SizedBox(width: 12),
              Center(child: custom),
            ] else if (trailing != null) ...[
              const SizedBox(width: 12),
              Center(
                child: ConstrainedBox(
                  // Chữ to: nhãn đuôi không lấn hết chỗ tiêu đề
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.32,
                  ),
                  child: Text(
                    trailing,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.labelSmall?.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: tone.textColor(context),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) return MergeSemantics(child: row);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(onTap: onTap, child: row),
      ),
    );
  }
}

/// Xếp các dòng với ngăn 1dp outlineVariant giữa hai dòng (.it+.it).
class ParentStatusRows extends StatelessWidget {
  const ParentStatusRows({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outlineVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: color),
          children[i],
        ],
      ],
    );
  }
}

/// Cột giờ của dòng lịch: rộng tối thiểu 44, giờ bắt đầu Nunito 800 13 +
/// giờ kết thúc 10.5 onSurfaceVariant.
class ParentTimeCell extends StatelessWidget {
  const ParentTimeCell({super.key, required this.start, this.end});

  final String start;
  final String? end;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 44),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            start,
            maxLines: 1,
            softWrap: false,
            style: tt.titleSmall?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              height: 1.15,
              color: cs.onSurface,
            ),
          ),
          if (end != null)
            Text(
              end!,
              maxLines: 1,
              softWrap: false,
              style: tt.labelSmall?.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: cs.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
