import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/cached_avatar.dart';

class InstructorReviewItem extends StatelessWidget {
  const InstructorReviewItem({
    super.key,
    required this.name,
    this.avatar,
    required this.isVerified,
    required this.date,
    required this.rating,
    required this.content,
    this.courseLabel,
    this.onCourseTap,
    this.trailing,
  });

  final String name;
  final String? avatar;
  final bool isVerified;
  final String date;
  final int rating;
  final String content;

  /// Khoá được đánh giá (đánh giá theo giảng viên gộp nhiều khoá).
  final String? courseLabel;
  final VoidCallback? onCourseTap;

  /// Hành động phụ ở góc phải (vd nút báo cáo).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final starColor = context.tokens.streak;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CachedAvatar(
            url: avatar,
            radius: 18,
            backgroundColor: cs.primaryContainer,
            name: name,
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (isVerified) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.verified_rounded,
                        size: AppIconSize.xs,
                        color: cs.primary,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      label: '$rating/5',
                      excludeSemantics: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          5,
                          (i) => Icon(
                            i < rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: AppIconSize.xs,
                            color: starColor,
                          ),
                        ),
                      ),
                    ),
                    if (date.isNotEmpty)
                      Text(
                        '  ·  $date',
                        style: tt.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                if (content.isNotEmpty) ...[
                  AppSpacing.vGap4,
                  Text(
                    content,
                    style: tt.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
                if (courseLabel case final label?)
                  InkWell(
                    onTap: onCourseTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tt.labelMedium?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
