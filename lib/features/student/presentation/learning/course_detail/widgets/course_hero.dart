import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';
import 'package:study/features/student/presentation/learning/widgets/course_delivery_mode_badge.dart';
import 'package:study/features/student/presentation/learning/widgets/thumbnail_placeholder.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'course_overview_tab.dart';

/// Đầu màn khi CHƯA đăng ký: ảnh bìa lớn, chip giá/trạng thái, tên,
/// GV · ★ · học viên, dải 4 số liệu, ghi chú quyền truy cập + công tắc khai giảng.
class CourseHero extends StatelessWidget {
  const CourseHero({
    super.key,
    required this.state,
    this.closed = false,
    this.intakeToggle,
  });

  final CourseDetailSuccess state;

  /// Khoá cohort chưa có lớp còn chỗ
  final bool closed;
  final Widget? intakeToggle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final course = state.course;
    final access = state.accessStatus;
    final note =
        (closed ? l10n.courseNoOpenClassSubtitle : null) ??
        courseAccessSubtitle(access, l10n);
    final isFree = access == CourseAccessStatus.free;
    final toggle = intakeToggle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: LayoutBuilder(
              builder: (context, c) => SizedBox(
                // Ảnh bìa 16:9, chặn cao để nội dung chính không bị đẩy xuống
                height: (c.maxWidth * 9 / 16).clamp(120.0, 180.0),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _CourseThumb(url: course?.thumbnailUrl, cacheWidth: 720),
                    Center(
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: cs.surface.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: cs.primary,
                          size: 28,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  _Chip(
                    label: courseAccessHeadline(
                      access,
                      effectiveCoursePrice(
                        course?.price ?? 0,
                        course?.discountPrice,
                      ).toDouble(),
                      l10n,
                    ),
                    fill: isFree
                        ? tokens.successContainer
                        : access == CourseAccessStatus.paid
                        ? cs.primaryContainer
                        : cs.surfaceContainerHighest,
                    ink: isFree
                        ? tokens.onSuccessContainer
                        : access == CourseAccessStatus.paid
                        ? cs.onPrimaryContainer
                        : cs.onSurfaceVariant,
                  ),
                  CourseDeliveryModeBadge(mode: course?.deliveryModeKind),
                ],
              ),
              AppSpacing.vGap8,
              Text(
                course?.title ?? l10n.course,
                style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              AppSpacing.vGap4,
              CourseMetaLine(course: course),
              if (note != null) ...[
                AppSpacing.vGap12,
                _AccessNote(text: note, warn: closed),
              ],
              if (toggle != null) ...[AppSpacing.vGap8, toggle],
              AppSpacing.vGap16,
              CourseStatStrip(course: course),
            ],
          ),
        ),
        AppSpacing.vGap12,
      ],
    );
  }
}

/// Đầu màn gọn khi ĐÃ đăng ký: ảnh nhỏ + tên + meta + tiến độ.
class CourseCompactHeader extends StatelessWidget {
  const CourseCompactHeader({super.key, required this.state});

  final CourseDetailSuccess state;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context)!;
    final course = state.course;
    final enrollment = state.enrollment;
    final percent = enrollment.progressPercentage;
    final isCompleted = percent >= 100;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox.square(
                  dimension: 64,
                  child: _CourseThumb(url: course?.thumbnailUrl),
                ),
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course?.title ?? l10n.course,
                      style: tt.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    CourseMetaLine(course: course),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vGap12,
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  l10n.lessonsCompleted(
                    enrollment.completedLessons,
                    enrollment.totalLessons,
                  ),
                  style: tt.labelLarge,
                ),
              ),
              AppSpacing.hGap8,
              Text(
                '${percent.toStringAsFixed(0)}%',
                style: tt.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: isCompleted ? tokens.success : cs.primary,
                ),
              ),
            ],
          ),
          AppSpacing.vGap8,
          AppProgressBar(
            value: percent / 100,
            height: 8,
            color: isCompleted ? tokens.success : cs.primary,
            semanticLabel: l10n.progress,
          ),
        ],
      ),
    );
  }
}

/// "GV · ★ 4.8 (12) · 86 học viên", tự xuống dòng khi hẹp.
class CourseMetaLine extends StatelessWidget {
  const CourseMetaLine({super.key, required this.course});

  final CourseModel? course;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final style = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final c = course;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          c?.instructorName ?? l10n.instructor,
          style: style?.copyWith(fontWeight: FontWeight.w700),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        // Text.rich để ★ + điểm tự xuống dòng khi chữ rất lớn
        Text.rich(
          TextSpan(
            children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: context.tokens.medalGold,
                ),
              ),
              TextSpan(
                text:
                    ' ${c?.averageRating.toStringAsFixed(1) ?? '0.0'} '
                    '(${_formatCount(c?.totalRatings ?? 0)})',
              ),
            ],
          ),
          style: style,
        ),
        Text(
          l10n.studentCourseHeroStudents(
            c?.totalStudents ?? 0,
            _formatCount(c?.totalStudents ?? 0),
          ),
          style: style,
        ),
      ],
    );
  }

  static String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }
}

/// Nhãn chip theo quyền truy cập server trả.
String courseAccessHeadline(
  CourseAccessStatus access,
  double price,
  AppLocalizations l10n,
) {
  return switch (access) {
    CourseAccessStatus.free => l10n.freeCourse,
    CourseAccessStatus.paid => formatCoursePrice(price),
    CourseAccessStatus.notForSale => l10n.studentCourseNotForSaleHeadline,
    CourseAccessStatus.unavailable => l10n.studentCourseUnavailableHeadline,
    CourseAccessStatus.notEligible => l10n.studentCourseNotEligibleHeadline,
    CourseAccessStatus.noOpenClass => l10n.courseNoOpenClassHeadline,
    CourseAccessStatus.enrolled => '',
  };
}

String? courseAccessSubtitle(CourseAccessStatus access, AppLocalizations l10n) {
  return switch (access) {
    // Khoá trả phí mua ngay trên app (giá + Mua ngay ở đáy)
    CourseAccessStatus.paid => null,
    CourseAccessStatus.notForSale => l10n.studentCourseNotForSaleSubtitle,
    CourseAccessStatus.unavailable => l10n.studentCourseUnavailableSubtitle,
    CourseAccessStatus.notEligible => l10n.studentCourseNotEligibleSubtitle,
    CourseAccessStatus.noOpenClass => l10n.courseNoOpenClassSubtitle,
    CourseAccessStatus.free || CourseAccessStatus.enrolled => null,
  };
}

// Format 1.000.000đ giống màn explore
String formatCoursePrice(double price) {
  final s = price.toInt().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
    buffer.write(s[i]);
  }
  buffer.write('đ');
  return buffer.toString();
}

class _CourseThumb extends StatelessWidget {
  const _CourseThumb({required this.url, this.cacheWidth = 200});

  final String? url;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final u = url;
    if (u == null || u.isEmpty) return ThumbnailPlaceholder(cs: cs);
    return CachedNetworkImage(
      imageUrl: u,
      fit: BoxFit.cover,
      memCacheWidth: cacheWidth,
      placeholder: (_, _) => ThumbnailPlaceholder(cs: cs),
      errorWidget: (_, _, _) => ThumbnailPlaceholder(cs: cs),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.fill, required this.ink});

  final String label;
  final Color fill;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: ink,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _AccessNote extends StatelessWidget {
  const _AccessNote({required this.text, this.warn = false});

  final String text;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final ink = warn ? tokens.streak : cs.primary;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: warn ? tokens.streakContainer : cs.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            warn ? Icons.event_busy_rounded : Icons.info_outline_rounded,
            size: 20,
            color: ink,
          ),
          AppSpacing.hGap8,
          Expanded(
            child: Text(
              text,
              key: const Key('course_access_subtitle'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: warn ? cs.onSurface : cs.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
