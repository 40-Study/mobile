import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/instructor/instructor_profile_cubit.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'widgets/instructor_course_list_tile.dart';
import 'widgets/instructor_course_navigation.dart';
import 'widgets/instructor_load_error.dart';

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
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(l10n.studentInstructorCoursesTitle),
        centerTitle: true,
        elevation: 0,
        backgroundColor: cs.surface,
      ),
      body: BlocBuilder<InstructorProfileCubit, InstructorProfileState>(
        builder: (context, state) {
          final profile = state.profile;
          if (profile == null) {
            return Center(
              child: state.status == InstructorProfileStatus.failure
                  ? InstructorLoadError(
                      failure: state.failure,
                      onRetry: () =>
                          context.read<InstructorProfileCubit>().retry(),
                    )
                  : const CircularProgressIndicator(),
            );
          }
          final courses = profile.courses;
          if (courses.isEmpty) {
            return Center(
              child: Padding(
                padding: AppSpacing.paddingScreenAll,
                child: Text(
                  l10n.studentInstructorNoCourses,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.sm,
              AppSpacing.screenPadding,
              32,
            ),
            itemCount: courses.length,
            separatorBuilder: (_, _) => AppSpacing.vGap12,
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
