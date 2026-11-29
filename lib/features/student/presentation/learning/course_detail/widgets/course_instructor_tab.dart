import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_state.dart';
import 'package:study/features/student/bloc/instructor/instructor_profile_cubit.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/features/student/presentation/learning/instructor_detail_screen.dart';
import 'package:study/features/student/presentation/learning/widgets/course_detail/course_detail_widgets.dart';
import 'package:study/features/student/presentation/learning/widgets/instructor_format.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/cached_avatar.dart';

class CourseInstructorTab extends StatelessWidget {
  const CourseInstructorTab({super.key, required this.state});

  final CourseDetailSuccess state;

  @override
  Widget build(BuildContext context) {
    final id = state.course?.instructorId?.trim() ?? '';
    // Chỉ fetch public-profile khi có instructor id; DI thiếu (test) thì ẩn số liệu
    if (id.isEmpty || !diContainer.isRegistered<InstructorProfileCubit>()) {
      return _InstructorTabBody(state: state, instructorId: id);
    }
    return BlocProvider(
      create: (_) => diContainer<InstructorProfileCubit>()..load(id),
      child: BlocBuilder<InstructorProfileCubit, InstructorProfileState>(
        builder: (context, profileState) => _InstructorTabBody(
          state: state,
          instructorId: id,
          profile: profileState.profile,
        ),
      ),
    );
  }
}

class _InstructorTabBody extends StatelessWidget {
  const _InstructorTabBody({
    required this.state,
    required this.instructorId,
    this.profile,
  });

  final CourseDetailSuccess state;
  final String instructorId;
  final PublicTeacherProfile? profile;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final course = state.course;
    final p = profile;
    final name =
        p?.displayName ??
        course?.instructorName ??
        l10n.studentInstructorFallbackName;
    // Hồ sơ ẩn → backend trả stats null; không có thì ẩn khối số liệu
    final stats = p != null && !p.profileHidden ? p.stats : null;
    final specialization = p != null && !p.profileHidden
        ? p.specialization
        : null;
    final canOpen = instructorId.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        InkWell(
          onTap: canOpen ? () => _navigateToInstructor(context, name) : null,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: isLight ? Colors.white : cs.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: cs.outlineVariant.withValues(alpha: 0.6),
                width: 0.8,
              ),
            ),
            child: Row(
              children: [
                CachedAvatar(
                  url: p != null ? p.avatarUrl : course?.instructorAvatar,
                  radius: 34,
                  backgroundColor: cs.primaryContainer,
                  name: name,
                ),
                AppSpacing.hGap16,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.slate900,
                        ),
                      ),
                      if (specialization != null)
                        Text(
                          specialization,
                          style: tt.bodyMedium?.copyWith(color: cs.slate500),
                        ),
                      if (stats != null) ...[
                        AppSpacing.vGap4,
                        Text(
                          '${l10n.studentInstructorCourseCount(stats.courseCount)}'
                          ' • '
                          '${l10n.studentInstructorStudentCount(stats.studentCount)}',
                          style: tt.labelSmall?.copyWith(color: cs.slate500),
                        ),
                      ],
                    ],
                  ),
                ),
                if (canOpen)
                  Icon(Icons.chevron_right_rounded, color: cs.slate400),
              ],
            ),
          ),
        ),
        if (stats != null) ...[
          AppSpacing.vGap24,
          Row(
            children: [
              InstructorStat(
                icon: Icons.menu_book_outlined,
                value: InstructorFormat.count(l10n, stats.courseCount),
                label: l10n.studentInstructorStatCourses,
              ),
              AppSpacing.hGap16,
              InstructorStat(
                icon: Icons.star_rounded,
                value: stats.reviewCount > 0
                    ? InstructorFormat.rating(l10n, stats.averageRating)
                    : l10n.studentInstructorNoRating,
                label: l10n.studentInstructorStatRating,
              ),
              AppSpacing.hGap16,
              InstructorStat(
                icon: Icons.people_outline,
                value: InstructorFormat.count(l10n, stats.studentCount),
                label: l10n.studentInstructorStatStudents,
              ),
            ],
          ),
        ],
        if (canOpen) ...[
          AppSpacing.vGap24,
          FilledButton.tonal(
            onPressed: () => _navigateToInstructor(context, name),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
            child: Text(l10n.studentInstructorViewPage),
          ),
        ],
      ],
    );
  }

  void _navigateToInstructor(BuildContext context, String name) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InstructorDetailScreen(
          instructorId: instructorId,
          instructorName: name,
          instructorAvatar:
              profile?.avatarUrl ?? state.course?.instructorAvatar,
        ),
      ),
    );
  }
}
