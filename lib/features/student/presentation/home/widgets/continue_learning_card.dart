import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/presentation/home/widgets/home_hero_card.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class ContinueLearningCard extends StatelessWidget {
  const ContinueLearningCard({
    super.key,
    required this.enrollment,
    this.onContinueTap,
    this.compact = false,
  });

  final EnrollmentModel enrollment;
  final VoidCallback? onContinueTap;

  /// true = 1 dòng phẳng (mục Học tiếp), false = thẻ nổi bật.
  final bool compact;

  // Initial từ chữ cuối tên (tên Việt: tên gọi ở cuối). Gọi khi tên đã có.
  static String _getInstructorInitial(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    return words.last.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final progress = (enrollment.progressPercentage / 100).clamp(0.0, 1.0);
    final progressLabel = enrollment.progressPercentage.toStringAsFixed(0);
    final course = enrollment.course;
    final l10n = AppLocalizations.of(context)!;
    // Thiếu tên giảng viên → ẩn avatar + tên, không dùng tên dự phòng.
    final rawInstructor = course?.instructorName?.trim();
    final instructorName = rawInstructor == null || rawInstructor.isEmpty
        ? null
        : rawInstructor;
    // Bài kế tiếp; không vượt quá tổng số bài nếu biết tổng.
    final total = enrollment.totalLessons;
    final nextLesson = total > 0
        ? (enrollment.completedLessons + 1).clamp(1, total)
        : enrollment.completedLessons + 1;

    final title = (course?.title.trim().isNotEmpty ?? false)
        ? course!.title
        : l10n.studentAchievementContinueCourseFallback;

    if (compact) {
      return _CompactRow(
        title: title,
        subtitle: [
          l10n.studentAchievementContinueLesson(nextLesson),
          ?instructorName,
        ].join(' · '),
        progress: progress,
        progressLabel: '$progressLabel%',
        imageUrl: course?.thumbnailUrl,
        onTap: onContinueTap,
      );
    }

    return HomeHeroCard(
      onTap: onContinueTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tag TIẾP TỤC HỌC thanh lịch góc trên bên trái
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Text(
              l10n.studentAchievementContinueTag,
              style: tt.labelSmall?.copyWith(
                color: cs.primary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
          ),
          AppSpacing.vGap12,
          LayoutBuilder(
            builder: (context, constraints) {
              final imageSize = constraints.maxWidth < 340 ? 80.0 : 88.0;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _CourseCover(size: imageSize, imageUrl: course?.thumbnailUrl),
                  AppSpacing.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        AppSpacing.vGap4,
                        // Thông tin bài học & Giảng viên kèm avatar mini
                        Row(
                          children: [
                            Text(
                              l10n.studentAchievementContinueLesson(nextLesson),
                              style: tt.bodySmall?.copyWith(color: cs.slate500),
                            ),
                            if (instructorName != null) ...[
                              Text(
                                ' • ',
                                style: tt.bodySmall?.copyWith(
                                  color: cs.slate500,
                                ),
                              ),
                              Container(
                                key: const ValueKey(
                                  'continue_learning_instructor_avatar',
                                ),
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: cs.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _getInstructorInitial(instructorName),
                                  // Vòng tròn 18px cố định: không scale, tên đầy đủ đã hiện bên cạnh
                                  textScaler: TextScaler.noScaling,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: cs.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  instructorName,
                                  style: tt.bodySmall?.copyWith(
                                    color: cs.slate600,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                        AppSpacing.vGap8,
                        // Thanh tiến độ & phần trăm
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 5,
                                  backgroundColor: cs.primaryContainer,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    cs.primary,
                                  ),
                                ),
                              ),
                            ),
                            AppSpacing.hGap8,
                            Text(
                              '$progressLabel%',
                              style: tt.labelSmall?.copyWith(
                                color: cs.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.hGap12,
                  // Nút tròn xanh CTA mũi tên (Affordance)
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cs.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: cs.onPrimary,
                      size: AppIconSize.md,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CourseCover extends StatelessWidget {
  const _CourseCover({required this.size, this.imageUrl});

  final double size;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl != null && imageUrl!.isNotEmpty)
              Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _PlaceholderCover(cs: cs),
              )
            else
              _PlaceholderCover(cs: cs),
            Center(
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: cs.surface.withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.sm,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: 20,
                  color: cs.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderCover extends StatelessWidget {
  const _PlaceholderCover({required this.cs});

  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: cs.primaryContainer,
      child: Icon(Icons.menu_book_rounded, size: 28, color: cs.primary),
    );
  }
}

/// Dòng "Học tiếp": ảnh nhỏ, tên khoá, bài kế tiếp, thanh tiến độ.
class _CompactRow extends StatelessWidget {
  const _CompactRow({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.progressLabel,
    this.imageUrl,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final double progress;
  final String progressLabel;
  final String? imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderMd,
      child: Padding(
        padding: AppSpacing.paddingVerticalMd,
        child: Row(
          children: [
            _CourseCover(size: AppIconSize.hero, imageUrl: imageUrl),
            AppSpacing.hGap12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tt.titleSmall,
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  AppSpacing.vGap4,
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: AppRadius.borderXs,
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: AppSpacing.xs,
                            backgroundColor: cs.primaryContainer,
                            color: cs.primary,
                          ),
                        ),
                      ),
                      AppSpacing.hGap8,
                      Text(
                        progressLabel,
                        style: tt.labelSmall?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.hGap8,
            Icon(Icons.play_circle_fill_rounded, color: cs.primary),
          ],
        ),
      ),
    );
  }
}
