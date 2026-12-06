import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import '../course_form_widgets.dart';

class TeacherExerciseSettings extends StatefulWidget {
  const TeacherExerciseSettings({required this.api, this.initial});
  final TeacherApi api;
  final Map<String, dynamic>? initial;
  @override
  State<TeacherExerciseSettings> createState() =>
      _TeacherExerciseSettingsState();
}

class _TeacherExerciseSettingsState extends State<TeacherExerciseSettings> {
  late final _title = TextEditingController(
    text: widget.initial?['title']?.toString(),
  );
  late final _description = TextEditingController(
    text: widget.initial?['description']?.toString(),
  );
  late final _language = TextEditingController(
    text:
        (widget.initial?['language'] as List<dynamic>?)?.join(', ') ?? 'python',
  );
  late final _starter = TextEditingController(
    text: widget.initial?['starter_code']?.toString(),
  );
  late final _time = TextEditingController(
    text: '${widget.initial?['time_limit'] ?? 2}',
  );
  late final _memory = TextEditingController(
    text: '${widget.initial?['memory_limit'] ?? 256}',
  );
  late final _pass = TextEditingController(
    text: '${widget.initial?['pass_percentage'] ?? 100}',
  );
  late String _difficulty =
      widget.initial?['difficulty']?.toString() ?? 'medium';
  @override
  void dispose() {
    for (final c in [
      _title,
      _description,
      _language,
      _starter,
      _time,
      _memory,
      _pass,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CourseFormPage(
      title: l10n.teacherExerciseSettingsTitle,
      fields: [
        courseField(
          _title,
          l10n.teacherExerciseFieldTitle,
          validator: (v) => (v ?? '').trim().length < 3 || v!.length > 255
              ? l10n.teacherNameLength3
              : null,
        ),
        courseField(
          _description,
          l10n.teacherExerciseFieldDescription,
          required: true,
          lines: 6,
        ),
        DropdownButtonFormField<String>(
          initialValue: _difficulty,
          decoration: InputDecoration(
            labelText: l10n.teacherExerciseFieldDifficulty,
          ),
          items: [
            DropdownMenuItem(
              value: 'easy',
              child: Text(l10n.teacherDifficultyEasy),
            ),
            DropdownMenuItem(
              value: 'medium',
              child: Text(l10n.teacherDifficultyMedium),
            ),
            DropdownMenuItem(
              value: 'hard',
              child: Text(l10n.teacherDifficultyHard),
            ),
          ],
          onChanged: (v) => setState(() => _difficulty = v!),
        ),
        courseField(
          _language,
          l10n.teacherExerciseFieldLanguages,
          required: true,
          helper: l10n.teacherExerciseLanguagesHelper,
          validator: (v) =>
              (v ?? '').split(',').map((s) => s.trim()).any((s) => s.isEmpty)
              ? l10n.teacherExerciseLanguagesError
              : null,
        ),
        courseField(_starter, l10n.teacherExerciseFieldStarter, lines: 6),
        courseField(
          _time,
          l10n.teacherExerciseFieldTimeLimit,
          keyboard: TextInputType.number,
          helper: l10n.teacherExerciseTimeLimitRange(
            teacherExerciseTimeLimitRange.min,
            teacherExerciseTimeLimitRange.max,
          ),
          validator: (v) => teacherExerciseTimeLimitError(v, l10n: l10n),
        ),
        courseField(
          _memory,
          l10n.teacherExerciseFieldMemory,
          keyboard: TextInputType.number,
          helper: l10n.teacherExerciseMemoryLimitRange(
            teacherExerciseMemoryLimitRange.min,
            teacherExerciseMemoryLimitRange.max,
          ),
          validator: (v) => teacherExerciseMemoryLimitError(v, l10n: l10n),
        ),
        courseField(
          _pass,
          l10n.teacherExerciseFieldPass,
          keyboard: TextInputType.number,
          validator: (v) {
            final n = int.tryParse(v ?? '');
            return n == null || n < 1 || n > 100
                ? l10n.teacherRange1To100
                : null;
          },
        ),
      ],
      onSave: () {
        final data = {
          'title': _title.text.trim(),
          'description': _description.text,
          'language': _language.text.split(',').map((s) => s.trim()).toList(),
          'starter_code': _starter.text,
          'difficulty': _difficulty,
          'time_limit': int.parse(_time.text.trim()),
          'memory_limit': int.parse(_memory.text.trim()),
          'pass_percentage': int.parse(_pass.text),
        };
        return teacherRepo<TeacherCourseContentRepository>(
          widget.api,
          TeacherCourseContentRepositoryImpl.new,
        ).saveExercise(data, exerciseId: widget.initial?['id']?.toString());
      },
    );
  }
}
