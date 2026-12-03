import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/instructor/instructor_profile_cubit.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'widgets/instructor_course_list_tile.dart';
import 'widgets/instructor_course_navigation.dart';
import 'widgets/instructor_load_error.dart';
import 'widgets/learning_list_parts.dart';

/// Toàn bộ khoá đã xuất bản của giảng viên (`public-profile.courses`).
class InstructorCoursesScreen extends StatelessWidget {
  const InstructorCoursesScreen({
    super.key,
    required this.instructorId,
    required this.instructorName,
    this.instructorAvatar,
    this.instructorTitle,
  });

  final String instructorId;
  final String instructorName;
  final String? instructorAvatar;
  final String? instructorTitle;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => diContainer<InstructorProfileCubit>()..load(instructorId),
      child: const _InstructorCoursesView(),
    );
  }
}

class _InstructorCoursesView extends StatelessWidget {
  const _InstructorCoursesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.surfaceBg,
      appBar: AppBar(title: Text(l10n.studentInstructorCoursesTitle)),
      body: BlocBuilder<InstructorProfileCubit, InstructorProfileState>(
        builder: (context, state) {
          final profile = state.profile;
          if (profile == null) {
            if (state.status == InstructorProfileStatus.failure) {
              return Center(
                child: SingleChildScrollView(
                  child: InstructorLoadError(
                    failure: state.failure,
                    onRetry: () =>
                        context.read<InstructorProfileCubit>().retry(),
                  ),
                ),
              );
            }
            return const SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.only(top: AppSpacing.sm),
              child: LearningRowsSkeleton(count: 6),
            );
          }
          final courses = profile.courses;
          if (courses.isEmpty) {
            return AppStateView(
              icon: Icons.menu_book_outlined,
              title: l10n.studentInstructorNoCourses,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.only(
              top: AppSpacing.xs,
              bottom: AppSpacing.xxl,
            ),
            itemCount: courses.length,
            separatorBuilder: (_, _) => const LearningRowDivider(indent: 80),
            itemBuilder: (context, i) => InstructorCourseListTile(
              course: courses[i],
              onTap: () => openInstructorCourse(context, courses[i].id),
            ),
          );
        },
      ),
    );
  }
}
