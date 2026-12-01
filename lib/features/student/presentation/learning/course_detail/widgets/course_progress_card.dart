import 'package:flutter/material.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class CourseProgressCard extends StatelessWidget {
  const CourseProgressCard({
    super.key,
    required this.state,
    required this.onContinue,
    required this.onViewCertificate,
    required this.onEnroll,
    this.noOpenClass = false,
    this.enrollPending = false,
    this.intakeToggle,
  });

  final CourseDetailSuccess state;
  final VoidCallback onContinue;
  final VoidCallback onViewCertificate;
  final VoidCallback? onEnroll;

  /// Khoá cohort chưa có lớp còn chỗ (open-classes) → ẩn nút ghi danh
  final bool noOpenClass;

  /// Đang kiểm tra lớp mở (khoá cohort) → tạm khoá nút ghi danh
  final bool enrollPending;

  /// Nút "Nhận thông báo khai giảng", hiện dưới dòng giá
  final Widget? intakeToggle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final l10n = AppLocalizations.of(context)!;
    final enrollment = state.enrollment;
    final course = state.course;
    final access = state.accessStatus;

    // Chưa enroll: hiển thị theo quyền truy cập server trả
    if (access != CourseAccessStatus.enrolled) {
      final closed =
          access == CourseAccessStatus.noOpenClass ||
          (noOpenClass &&
              (access == CourseAccessStatus.free ||
                  access == CourseAccessStatus.paid));
      final toggle = intakeToggle;
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [cs.primary, const Color(0xFF2A48A5)],
            ),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: [
              BoxShadow(
                color: cs.primary.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _headline(access, course?.price ?? 0, l10n),
                          style: tt.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        AppSpacing.vGap4,
                        Text(
                          (closed ? l10n.courseNoOpenClassSubtitle : null) ??
                              _subtitle(access, l10n) ??
                              '${l10n.lessonCount(course?.totalLessons ?? 0)} • ${l10n.minuteCount(course?.totalDurationMins ?? 0)}',
                          key: const Key('course_access_subtitle'),
                          style: tt.bodySmall?.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  // Chỉ khóa free có CTA; paid chưa có order/payment trên app
                  if (access == CourseAccessStatus.free &&
                      onEnroll != null &&
                      !closed)
                    FilledButton(
                      key: const Key('course_enroll_button'),
                      onPressed: state.isEnrolling || enrollPending
                          ? null
                          : onEnroll,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: cs.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                      ),
                      child: state.isEnrolling || enrollPending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              l10n.enrollNow,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                ],
              ),
              if (toggle != null) ...[AppSpacing.vGap12, toggle],
            ],
          ),
        ),
      );
    }

    final progress = (enrollment.progressPercentage / 100).clamp(0.0, 1.0);
    final isCompleted = enrollment.progressPercentage >= 100;

    // Completed: show celebratory milestone card with certificate button
    if (isCompleted) {
      final isLight = Theme.of(context).brightness == Brightness.light;
      final accentColor = cs.secondary;

      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md + 4),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: accentColor.withValues(alpha: isLight ? 0.35 : 0.45),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: isLight ? 0.06 : 0.15),
                blurRadius: 14,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top milestone row: badge + text
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(
                        alpha: isLight ? 0.12 : 0.22,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.25),
                        width: 0.8,
                      ),
                    ),
                    child: Icon(
                      Icons.workspace_premium_rounded,
                      color: accentColor,
                      size: 26,
                    ),
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: accentColor.withValues(
                                  alpha: isLight ? 0.1 : 0.2,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.full,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified_rounded,
                                    size: 11,
                                    color: accentColor,
                                  ),
                                  const SizedBox(width: 3.5),
                                  Text(
                                    l10n.studentCourseCompletedBadge,
                                    style: tt.labelSmall?.copyWith(
                                      color: accentColor,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '100%',
                              style: tt.labelSmall?.copyWith(
                                color: accentColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        AppSpacing.vGap4,
                        Text(
                          l10n.studentCourseCertificateTitle,
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.studentCourseCertificateDesc,
                          style: tt.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.35,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              AppSpacing.vGap12,
              // Action Button
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('course_view_certificate_button'),
                  onPressed:
                      state.certificateStatus ==
                          CourseCertificateStatus.inProgress
                      ? null
                      : onViewCertificate,
                  icon: const Icon(Icons.card_membership_rounded, size: 17),
                  label: Text(l10n.viewCertificateButton),
                  style: FilledButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: cs.onSecondary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    textStyle: tt.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // In progress
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: isLight ? Colors.white : cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: cs.outlineVariant.withValues(alpha: 0.6),
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: cs.shadow.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          l10n.progress,
                          style: tt.labelMedium?.copyWith(
                            color: cs.slate600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${enrollment.progressPercentage.toStringAsFixed(0)}%',
                        style: tt.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.vGap8,
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: cs.outlineVariant.withValues(
                        alpha: 0.25,
                      ),
                      valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                    ),
                  ),
                  AppSpacing.vGap8,
                  Text(
                    l10n.lessonsCompleted(
                      enrollment.completedLessons,
                      enrollment.totalLessons,
                    ),
                    style: tt.bodySmall?.copyWith(
                      color: cs.slate500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.hGap16,
            FilledButton(
              onPressed: onContinue,
              style: FilledButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.play_arrow_rounded, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    l10n.continueLearning,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _headline(
    CourseAccessStatus access,
    double price,
    AppLocalizations l10n,
  ) {
    return switch (access) {
      CourseAccessStatus.free => l10n.freeCourse,
      CourseAccessStatus.paid => _formatPrice(price),
      CourseAccessStatus.notForSale => l10n.studentCourseNotForSaleHeadline,
      CourseAccessStatus.unavailable => l10n.studentCourseUnavailableHeadline,
      CourseAccessStatus.notEligible => l10n.studentCourseNotEligibleHeadline,
      CourseAccessStatus.noOpenClass => l10n.courseNoOpenClassHeadline,
      CourseAccessStatus.enrolled => '',
    };
  }

  String? _subtitle(CourseAccessStatus access, AppLocalizations l10n) {
    return switch (access) {
      CourseAccessStatus.paid => l10n.studentCoursePaidSubtitle,
      CourseAccessStatus.notForSale => l10n.studentCourseNotForSaleSubtitle,
      CourseAccessStatus.unavailable => l10n.studentCourseUnavailableSubtitle,
      CourseAccessStatus.notEligible => l10n.studentCourseNotEligibleSubtitle,
      CourseAccessStatus.noOpenClass => l10n.courseNoOpenClassSubtitle,
      CourseAccessStatus.free || CourseAccessStatus.enrolled => null,
    };
  }

  // Format 1.000.000đ giống màn explore
  static String _formatPrice(double price) {
    final s = price.toInt().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
      buffer.write(s[i]);
    }
    buffer.write('đ');
    return buffer.toString();
  }
}
