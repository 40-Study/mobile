import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import '../widgets/teacher_ui.dart';

import 'course_metadata_editor.dart';
import 'course_outline_screen.dart';
import 'widgets/course_detail_header.dart';
import 'widgets/course_outline_action.dart';
import 'widgets/course_management_actions.dart';
import 'widgets/course_review_section.dart';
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
  bool _busy = false;
  bool _moneyHidden = true;
  Object? _error;
  void _reload() => setState(() => _generation++);
  Future<void> _review(Map<String, dynamic> course) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _performReview(course);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _performReview(Map<String, dynamic> course) async {
    final pending = course['status'] == 'pending_review';
    if (!pending) {
      try {
        final sections = teacherList(
          await widget.api.get('/courses/${widget.courseId}/sections/'),
          keys: const ['sections'],
        );
        if (!mounted) return;
        final lessons = [
          for (final section in sections) ...teacherList(section['lessons']),
        ];
        final empty = <String>[];
        for (final lesson in lessons) {
          final contents = teacherList(
            await widget.api.get('/lessons/${lesson['id']}/contents/'),
            keys: const ['contents'],
          );
          if (contents.isEmpty) empty.add('${lesson['title']}');
        }
        if (!mounted) return;
        if (lessons.isEmpty || empty.isNotEmpty) {
          await showDialog<void>(
            context: context,
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;
              return AlertDialog(
                title: Text(l10n.teacherCourseOutlineNotReady),
                content: Text(
                  lessons.isEmpty
                      ? l10n.teacherCourseNeedLesson
                      : l10n.teacherCourseEmptyLessons(empty.join('\n')),
                ),
                actions: [
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _open(
                        TeacherCourseOutlineScreen(
                          api: widget.api,
                          courseId: widget.courseId,
                          writable: teacherCourseWritable(course),
                        ),
                      );
                    },
                    child: Text(l10n.teacherCourseOpenOutline),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.teacherGotIt),
                  ),
                ],
              );
            },
          );
          return;
        }
      } catch (error) {
        if (mounted) setState(() => _error = error);
        return;
      }
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (!await teacherConfirmSheet(
      context,
      title: pending
          ? l10n.teacherCourseWithdrawTitle
          : l10n.teacherCourseSubmitTitle,
      message: pending
          ? l10n.teacherCourseWithdrawBody
          : l10n.teacherCourseSubmitBody,
      confirmLabel: l10n.confirm,
      cancelLabel: l10n.cancel,
    )) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.api.post(
        '/courses/${widget.courseId}/${pending ? 'withdraw-review' : 'submit-review'}',
      );
      if (mounted) _reload();
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
        final writable = teacherCourseWritable(course);
        final status = '${course['status'] ?? ''}';
        void openOutline() => _open(
          TeacherCourseOutlineScreen(
            api: widget.api,
            courseId: widget.courseId,
            writable: writable && status != 'published',
          ),
        );
        final l10n = AppLocalizations.of(context)!;
        return Column(
          children: [
            Expanded(
              child: ListView(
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
                  CourseOutlineAction(
                    writable: writable && status != 'published',
                    onOpen: openOutline,
                    api: widget.api,
                    courseId: widget.courseId,
                  ),
                  const Divider(height: 1),
                  CourseManagementActions(
                    writable: writable,
                    onEdit: () => _open(
                      CourseMetadataEditor(api: widget.api, course: course),
                    ),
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
                  if (status == 'pending_review')
                    TeacherSection(
                      children: [Text(l10n.teacherReviewPendingHint)],
                    ),
                  if (status == 'archived')
                    TeacherSection(
                      children: [Text(l10n.teacherReviewArchivedHint)],
                    ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: CourseReviewSection(
                course: course,
                busy: _busy,
                error: _error,
                onReview: () => _review(course),
                onRetry: _reload,
              ),
            ),
          ],
        );
      },
    ),
  );
}
