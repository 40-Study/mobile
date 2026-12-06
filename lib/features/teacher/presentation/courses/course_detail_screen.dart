import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/courses/teacher_course_detail_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';

import '../advanced/teacher_discussions_screen.dart';
import '../widgets/teacher_ui.dart';
import 'course_outline_screen.dart';
import 'teacher_course_members_screen.dart';
import 'teacher_course_reviews_screen.dart';
import 'widgets/course_detail_header.dart';
import 'widgets/course_management_actions.dart';
import 'widgets/course_outline_action.dart';

class TeacherCourseDetailScreen extends StatelessWidget {
  const TeacherCourseDetailScreen({
    super.key,
    required this.api,
    required this.courseId,
  });
  final TeacherApi api;
  final String courseId;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherCourseDetailCubit(
      courses: teacherRepo<TeacherCourseRepository>(
        api,
        TeacherCourseRepositoryImpl.new,
      ),
      content: teacherRepo<TeacherCourseContentRepository>(
        api,
        TeacherCourseContentRepositoryImpl.new,
      ),
      courseId: courseId,
    )..load(),
    child: _TeacherCourseDetailView(api: api, courseId: courseId),
  );
}

class _TeacherCourseDetailView extends StatefulWidget {
  const _TeacherCourseDetailView({required this.api, required this.courseId});
  final TeacherApi api;
  final String courseId;
  @override
  State<_TeacherCourseDetailView> createState() =>
      _TeacherCourseDetailViewState();
}

class _TeacherCourseDetailViewState extends State<_TeacherCourseDetailView> {
  bool _moneyHidden = true;
  TeacherCourseDetailCubit get _cubit =>
      context.read<TeacherCourseDetailCubit>();
  Future<void> _open(Widget page) async {
    await Navigator.push<dynamic>(
      context,
      teacherRoute(context, builder: (_) => page),
    );
    if (mounted) await _cubit.refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
    appBar: AppBar(
      title: Text(AppLocalizations.of(context)!.teacherCourseDetailTitle),
      actions: [
        IconButton(
          tooltip: _moneyHidden
              ? AppLocalizations.of(context)!.teacherMoneyShow
              : AppLocalizations.of(context)!.teacherMoneyHide,
          onPressed: () => setState(() => _moneyHidden = !_moneyHidden),
          icon: Icon(
            _moneyHidden
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
        IconButton(
          onPressed: _cubit.refresh,
          tooltip: AppLocalizations.of(context)!.reload,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body:
        BlocBuilder<
          TeacherCourseDetailCubit,
          TeacherLoadState<TeacherCourseDetailData>
        >(
          builder: (context, state) => TeacherLoadView<TeacherCourseDetailData>(
            state: state,
            onRetry: _cubit.load,
            builder: _body,
          ),
        ),
  );

  Widget _body(BuildContext context, TeacherCourseDetailData detail) {
    final course = detail.course;
    final status = detail.status;
    // Mobile chỉ xem khoá học: giáo trình/nội dung luôn read-only
    void openOutline() => _open(
      TeacherCourseOutlineScreen(
        api: widget.api,
        courseId: widget.courseId,
        writable: false,
      ),
    );
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        CourseDetailHeader(course: course, moneyHidden: _moneyHidden),
        if (status == 'rejected' &&
            '${course['rejection_reason'] ?? ''}'.isNotEmpty)
          TeacherNote(
            text: '${course['rejection_reason']}',
            tone: TeacherTone.danger,
          ),
        const Divider(height: 1),
        TeacherNote(
          key: const Key('teacher_course_edit_on_web'),
          text: l10n.teacherCoursesEditOnWeb,
          icon: Icons.desktop_windows_outlined,
        ),
        CourseOutlineAction(
          writable: false,
          onOpen: openOutline,
          sections: detail.sections,
          sectionsFailure: detail.sectionsFailure,
          onRetry: _cubit.refresh,
        ),
        const Divider(height: 1),
        CourseManagementActions(
          onDiscussions: () => _open(
            TeacherDiscussionsScreen(
              api: widget.api,
              courseId: widget.courseId,
              teacherId: course['instructor_id']?.toString(),
            ),
          ),
          onReviews: () => _open(
            TeacherCourseReviewsScreen(
              api: widget.api,
              courseId: widget.courseId,
            ),
          ),
          onEnrollments: () => _open(
            TeacherCourseMembersScreen(
              api: widget.api,
              courseId: widget.courseId,
            ),
          ),
        ),
        if (status == 'archived')
          TeacherSection(children: [Text(l10n.teacherReviewArchivedHint)]),
      ],
    );
  }
}
