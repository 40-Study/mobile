import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import '../widgets/teacher_ui.dart';

import 'course_outline_screen.dart';
import 'widgets/course_detail_header.dart';
import 'widgets/course_outline_action.dart';
import 'widgets/course_management_actions.dart';
import 'teacher_course_members_screen.dart';
import 'teacher_course_reviews_screen.dart';
import '../advanced/teacher_discussions_screen.dart';

class TeacherCourseDetailScreen extends StatefulWidget {
  const TeacherCourseDetailScreen({
    super.key,
    required this.api,
    required this.courseId,
  });
  final TeacherApi api;
  final String courseId;
  @override
  State<TeacherCourseDetailScreen> createState() =>
      _TeacherCourseDetailScreenState();
}

class _TeacherCourseDetailScreenState extends State<TeacherCourseDetailScreen> {
  int _generation = 0;
  bool _moneyHidden = true;
  void _reload() => setState(() => _generation++);
  Future<void> _open(Widget page) async {
    await Navigator.push<dynamic>(
      context,
      teacherRoute(context, builder: (_) => page),
    );
    if (mounted) _reload();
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
          onPressed: _reload,
          tooltip: AppLocalizations.of(context)!.reload,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: TeacherAsyncView<dynamic>(
      key: ValueKey(_generation),
      load: () => widget.api.get('/courses/${widget.courseId}'),
      builder: (context, raw) {
        final course = teacherMap(raw);
        final status = '${course['status'] ?? ''}';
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
              api: widget.api,
              courseId: widget.courseId,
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
      },
    ),
  );
}
