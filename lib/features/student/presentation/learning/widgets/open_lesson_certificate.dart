import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/l10n/app_localizations.dart';

Future<void> openLessonCertificate(
  BuildContext context,
  LessonModel lesson, {
  String? enrollmentId,
  String? courseId,
}) async {
  try {
    // Không scan mọi enrollment khi route thiếu course context.
    if (enrollmentId == null && (courseId == null || courseId.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.studentCertificateCourseUnknown,
          ),
        ),
      );
      return;
    }
    if (!context.mounted) return;
    final id = enrollmentId ?? courseId;
    if (id == null) throw StateError('Missing enrollment');
    await Navigator.of(context).push(
      courseDetailRoute(
        id,
        isEnrollment: enrollmentId != null,
        openCertificate: true,
      ),
    );
  } catch (_) {
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.certificateIssueError(l10n.errorUnknown))),
    );
  }
}
