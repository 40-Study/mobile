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

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CachedAvatar(
                url: avatar,
                radius: 20,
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
                            style: tt.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (isVerified) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: cs.primary,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      date,
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vGap8,
          Row(
            children: List.generate(
              5,
              (i) => Icon(
                i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 16,
                color: Colors.amber,
              ),
            ),
          ),
          if (courseLabel case final label?) ...[
            AppSpacing.vGap4,
            InkWell(
              onTap: onCourseTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.labelMedium?.copyWith(color: cs.primary),
                ),
              ),
            ),
          ],
          if (content.isNotEmpty) ...[
            AppSpacing.vGap8,
            Text(
              content,
              style: tt.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
