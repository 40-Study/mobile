import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import '../course_form_widgets.dart';

class TeacherQuizSettings extends StatefulWidget {
  const TeacherQuizSettings({
    required this.api,
    required this.courseId,
    required this.lessonId,
    this.initial,
  });
  final TeacherApi api;
  final String courseId;
  final String lessonId;
  final Map<String, dynamic>? initial;
  @override
  State<TeacherQuizSettings> createState() => _TeacherQuizSettingsState();
}

class _TeacherQuizSettingsState extends State<TeacherQuizSettings> {
  late final _title = TextEditingController(
    text: widget.initial?['title']?.toString(),
  );
  late final _description = TextEditingController(
    text: widget.initial?['description']?.toString(),
  );
  late final _pass = TextEditingController(
    text: '${widget.initial?['pass_percentage'] ?? 70}',
  );
  late final _attempts = TextEditingController(
    text: '${widget.initial?['max_attempts'] ?? 3}',
  );
  late final _minutes = TextEditingController(
    text: widget.initial?['time_limit_minutes']?.toString(),
  );
  late bool _shuffleQuestions = widget.initial?['shuffle_questions'] == true;
  late bool _shuffleAnswers = widget.initial?['shuffle_answers'] == true;
  late bool _showCorrect = widget.initial?['show_correct_answers'] == true;
  @override
  void dispose() {
    for (final c in [_title, _description, _pass, _attempts, _minutes]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CourseFormPage(
      title: l10n.teacherQuizSettingsTitle,
      fields: [
        courseField(
          _title,
          l10n.teacherQuizFieldTitle,
          validator: (v) => (v ?? '').trim().length < 3 || v!.length > 255
              ? l10n.teacherNameLength3
              : null,
        ),
        courseField(_description, l10n.teacherFieldDescription, lines: 3),
        courseField(
          _pass,
          l10n.teacherQuizFieldPass,
          keyboard: TextInputType.number,
          validator: (v) {
            final n = double.tryParse(v ?? '');
            return n == null || !n.isFinite || n < 0 || n > 100
                ? l10n.teacherRange0To100
                : null;
          },
        ),
        courseField(
          _attempts,
          l10n.teacherQuizFieldAttempts,
          keyboard: TextInputType.number,
          validator: (v) {
            final n = int.tryParse(v ?? '');
            return n == null || n < 1 || n > 100
                ? l10n.teacherRange1To100
                : null;
          },
        ),
        courseField(
          _minutes,
          l10n.teacherQuizFieldTimeLimit,
          keyboard: TextInputType.number,
          validator: (v) => (v ?? '').isEmpty || (int.tryParse(v!) ?? 0) > 0
              ? null
              : l10n.teacherQuizMinutesError,
        ),
        courseSwitch(
          l10n.teacherQuizShuffleQuestions,
          _shuffleQuestions,
          (v) => setState(() => _shuffleQuestions = v),
        ),
        courseSwitch(
          l10n.teacherQuizShuffleAnswers,
          _shuffleAnswers,
          (v) => setState(() => _shuffleAnswers = v),
        ),
        courseSwitch(
          l10n.teacherQuizShowCorrect,
          _showCorrect,
          (v) => setState(() => _showCorrect = v),
        ),
      ],
      onSave: () {
        final data = {
          'title': _title.text.trim(),
          'description': _description.text,
          'pass_percentage': double.parse(_pass.text),
          'max_attempts': int.parse(_attempts.text),
          'time_limit_minutes': _minutes.text.trim().isEmpty
              ? null
              : int.parse(_minutes.text),
          'shuffle_questions': _shuffleQuestions,
          'shuffle_answers': _shuffleAnswers,
          'show_correct_answers': _showCorrect,
          if (widget.initial == null) 'course_id': widget.courseId,
          if (widget.initial == null) 'lesson_id': widget.lessonId,
        };
        return teacherRepo<TeacherCourseContentRepository>(
          widget.api,
          TeacherCourseContentRepositoryImpl.new,
        ).saveQuiz(data, quizId: widget.initial?['id']?.toString());
      },
    );
  }
}
