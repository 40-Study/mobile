import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_surface.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/theme/theme.dart';

import 'course_form_widgets.dart';
import 'course_outline_screen.dart';
import 'widgets/course_detail_header.dart';
import 'widgets/course_enrollments.dart';
import 'widgets/course_review_section.dart';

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
  int _revision = 0;
  bool _busy = false;
  Object? _error;

  void _reload() => setState(() {
    _error = null;
    _revision++;
  });

  Future<void> _review(Map<String, dynamic> course) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final pending = course['status'] == 'pending_review';
    try {
      final confirmed = pending
          ? await courseConfirm(
              context,
              'Rút yêu cầu duyệt?',
              'Khóa trở về nháp để bạn tiếp tục chỉnh sửa trên web.',
              confirm: 'Rút yêu cầu',
              cancel: 'Giữ yêu cầu',
            )
          : await courseConfirm(
              context,
              'Gửi khóa học để duyệt?',
              '“${course['title'] ?? 'Khóa học'}” sẽ được kiểm tra trước khi '
                  'tiếp nhận. Bạn không thể chỉnh sửa khi đang chờ duyệt.',
              confirm: 'Gửi duyệt',
            );
      if (!confirmed || !mounted) return;
      // Server là nguồn kiểm tra duy nhất, tránh chặn nhầm bài chỉ có quiz
      await widget.api.post(
        '/courses/${widget.courseId}/${pending ? 'withdraw-review' : 'submit-review'}',
      );
      if (mounted) _reload();
    } catch (error) {
      if (!mounted) return;
      final gaps = teacherCourseReviewGaps(error);
      if (gaps == null) {
        setState(() => _error = error);
      } else {
        await _showGaps(gaps);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showGaps(List<String> gaps) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: const Text('Cần bổ sung trên web'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final gap in gaps) ...[Text('• $gap'), AppSpacing.vGap8],
          const Text('Mở 40Study trên trình duyệt để chỉnh sửa rồi gửi lại.'),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đã hiểu'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Chi tiết khóa học'),
      actions: [
        IconButton(
          onPressed: _reload,
          tooltip: 'Tải lại',
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: TeacherAsyncView<dynamic>(
      refreshToken: _revision,
      load: () => widget.api.get('/courses/${widget.courseId}'),
      builder: (context, raw) {
        final course = teacherMap(raw);
        return ListView(
          padding: AppSpacing.paddingLg,
          children: [
            CourseDetailHeader(course: course),
            AppSpacing.vGap16,
            TeacherSurface(
              padding: EdgeInsets.zero,
              showShadow: false,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.auto_stories_outlined),
                    title: const Text('Giáo trình'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => teacherPush<void>(
                      context,
                      TeacherCourseOutlineScreen(
                        api: widget.api,
                        courseId: widget.courseId,
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.people_outline),
                    title: const Text('Học viên'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => teacherPush<void>(
                      context,
                      CourseEnrollments(
                        api: widget.api,
                        courseId: widget.courseId,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (const [
              'draft',
              'rejected',
              'pending_review',
              'archived',
            ].contains(course['status'])) ...[
              AppSpacing.vGap16,
              CourseReviewSection(
                course: course,
                busy: _busy,
                error: _error,
                onReview: () => _review(course),
                onRetry: _reload,
              ),
            ],
          ],
        );
      },
    ),
  );
}
