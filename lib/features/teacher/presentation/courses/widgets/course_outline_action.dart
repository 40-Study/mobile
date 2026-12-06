import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/app_list_row.dart';

/// Lối vào giáo trình + tóm tắt chương (dữ liệu do màn chi tiết khoá tải).
class CourseOutlineAction extends StatelessWidget {
  const CourseOutlineAction({
    super.key,
    required this.writable,
    required this.onOpen,
    this.sections,
    this.sectionsFailure,
    this.onRetry,
  });
  final bool writable;
  final VoidCallback onOpen;

  /// null (và không lỗi) = chỉ hiện lối vào, không có tóm tắt.
  final List<Map<String, dynamic>>? sections;
  final Failure? sectionsFailure;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final action = AppListRow(
      title: l10n.teacherCourseOutline,
      subtitle: writable ? null : l10n.teacherCourseOutlineReadOnly,
      onTap: onOpen,
    );
    final failure = sectionsFailure;
    final sections = this.sections;
    if (failure != null) {
      return Column(
        children: [
          action,
          TeacherErrorView(failure: failure, onRetry: onRetry ?? () {}),
        ],
      );
    }
    if (sections == null) return action;
    return Column(
      children: [
        action,
        TeacherSection(
          children: [
            if (sections.isEmpty) Text(l10n.teacherOutlineEmpty),
            if (sections.isNotEmpty)
              Text(
                l10n.teacherOutlineSummary(
                  sections.length,
                  sections.fold<int>(
                    0,
                    (n, s) => n + teacherList(s['lessons']).length,
                  ),
                ),
              ),
            for (final section in sections)
              AppListRow(
                title: '${section['title'] ?? ''}',
                subtitle: l10n.teacherCourseLessonCount(
                  teacherList(section['lessons']).length,
                ),
                onTap: onOpen,
              ),
          ],
        ),
      ],
    );
  }
}
