import 'package:flutter/material.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/theme/theme.dart';

/// Khối tóm tắt đầu màn con (v7): nền primaryContainer radius 16, margin
/// 12/16, padding 14×16; tiêu đề Nunito 900 20 + 1 dòng phụ + tối đa 3 số
/// Nunito 900 22 (nhãn 11.5/700).
///
/// Mỗi màn con chỉ một khối. Màn danh sách thuần không dùng.
/// ```dart
/// ParentSummaryBlock(
///   title: 'Minh Anh', subtitle: 'Tháng 12',
///   stats: [ParentSummaryStat(value: '92%', label: l10n.attendance)],
/// )
/// ```
class ParentSummaryBlock extends StatelessWidget {
  const ParentSummaryBlock({
    super.key,
    required this.title,
    this.subtitle,
    this.stats = const [],
  });

  final String title;
  final String? subtitle;
  final List<ParentSummaryStat> stats;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final ink = cs.onPrimaryContainer;
    return Container(
      key: const Key('parent_summary_block'),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: tt.titleLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                height: 1.15,
                color: ink,
              ),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.bodySmall?.copyWith(fontSize: 12, color: ink),
            ),
          ],
          if (stats.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tối đa 3 số; dư thì bỏ
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: i < stats.length
                        ? _SummaryStatCell(stat: stats[i])
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryStatCell extends StatelessWidget {
  const _SummaryStatCell({required this.stat});

  final ParentSummaryStat stat;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    // Trung tính dùng màu chữ khối; mức khác theo tone
    final valueColor = stat.tone == ParentTone.neutral
        ? cs.onPrimaryContainer
        : stat.tone.textColor(context);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            stat.displayValue,
            maxLines: 1,
            style: tt.headlineSmall?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              height: 1.1,
              color: valueColor,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          stat.label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: tt.labelSmall?.copyWith(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: cs.onPrimaryContainer,
          ),
        ),
      ],
    );
    return MergeSemantics(
      child: Semantics(
        button: stat.onTap != null,
        child: InkWell(
          key: stat.key,
          onTap: stat.onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: content,
          ),
        ),
      ),
    );
  }
}
