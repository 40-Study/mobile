import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import '../course_form_widgets.dart';

class OutlineItemEditor extends StatefulWidget {
  const OutlineItemEditor({
    super.key,
    required this.api,
    required this.courseId,
    required this.order,
    this.sectionId,
    this.initial,
  });
  final TeacherApi api;
  final String courseId;

  /// Có [sectionId] = soạn bài học trong chương đó; null = soạn chương.
  final String? sectionId;
  bool get lesson => sectionId != null;
  final int order;
  final Map<String, dynamic>? initial;
  @override
  State<OutlineItemEditor> createState() => _OutlineItemEditorState();
}

class _OutlineItemEditorState extends State<OutlineItemEditor> {
  late final _title = TextEditingController(
    text: widget.initial?['title']?.toString(),
  );
  late final _description = TextEditingController(
    text: widget.initial?['description']?.toString(),
  );
  late final _minutes = TextEditingController(
    text: '${widget.initial?['duration_minutes'] ?? 0}',
  );
  late bool _preview = widget.initial?['is_preview'] == true;
  late bool _mandatory = widget.initial?['is_mandatory'] == true;
  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _minutes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CourseFormPage(
      title: widget.initial == null
          ? (widget.lesson
                ? l10n.teacherOutlineAddLesson
                : l10n.teacherOutlineAddSection)
          : (widget.lesson
                ? l10n.teacherOutlineEditLesson
                : l10n.teacherOutlineEditSection),
      fields: [
        courseField(
          _title,
          l10n.teacherFieldTitle,
          validator: (v) => (v ?? '').trim().length < 2 || v!.length > 255
              ? l10n.teacherTitleLength2
              : null,
        ),
        courseField(_description, l10n.teacherFieldDescription, lines: 3),
        if (widget.lesson) ...[
          courseField(
            _minutes,
            l10n.teacherLessonFieldMinutes,
            keyboard: TextInputType.number,
            validator: (v) => (int.tryParse(v ?? '') ?? -1) < 0
                ? l10n.teacherLessonMinutesError
                : null,
          ),
          courseSwitch(
            l10n.teacherLessonFieldPreview,
            _preview,
            (v) => setState(() => _preview = v),
          ),
          courseSwitch(
            l10n.teacherLessonFieldMandatory,
            _mandatory,
            (v) => setState(() => _mandatory = v),
          ),
        ],
      ],
      onSave: () {
        final repo = teacherRepo<TeacherCourseContentRepository>(
          widget.api,
          TeacherCourseContentRepositoryImpl.new,
        );
        final id = widget.initial?['id']?.toString();
        final payload = {
          'title': _title.text.trim(),
          'description': _description.text.trim(),
          if (widget.initial == null) 'display_order': widget.order,
          if (widget.lesson) 'duration_minutes': int.parse(_minutes.text),
          if (widget.lesson) 'is_preview': _preview,
          if (widget.lesson) 'is_mandatory': _mandatory,
        };
        final sectionId = widget.sectionId;
        return sectionId != null
            ? repo.saveLesson(sectionId, payload, lessonId: id)
            : repo.saveSection(widget.courseId, payload, sectionId: id);
      },
    );
  }
}
