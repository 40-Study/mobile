import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import '../course_form_widgets.dart';

const teacherQuestionTypeKeys = [
  'single_choice',
  'multiple_choice',
  'true_false',
  'fill_blank',
  'essay',
];

// Nhãn loại câu hỏi; null khi type lạ từ backend
String? teacherQuestionTypeName(AppLocalizations l10n, String? type) =>
    switch (type) {
      'single_choice' => l10n.teacherQuestionTypeSingle,
      'multiple_choice' => l10n.teacherQuestionTypeMultiple,
      'true_false' => l10n.teacherQuestionTypeTrueFalse,
      'fill_blank' => l10n.teacherQuestionTypeFillBlank,
      'essay' => l10n.teacherQuestionTypeEssay,
      _ => null,
    };

class TeacherQuestionEditor extends StatefulWidget {
  const TeacherQuestionEditor({
    required this.api,
    required this.quizId,
    required this.order,
    this.initial,
  });
  final TeacherApi api;
  final String quizId;
  final int order;
  final Map<String, dynamic>? initial;
  @override
  State<TeacherQuestionEditor> createState() => _TeacherQuestionEditorState();
}

class _TeacherQuestionEditorState extends State<TeacherQuestionEditor> {
  late String _type =
      widget.initial?['question_type']?.toString() ?? 'single_choice';
  late final _question = TextEditingController(
    text: widget.initial?['question_text']?.toString(),
  );
  late final _explanation = TextEditingController(
    text: widget.initial?['explanation']?.toString(),
  );
  late final _points = TextEditingController(
    text: '${widget.initial?['points'] ?? 1}',
  );
  late final _answers = <TextEditingController>[
    for (final a in teacherList(widget.initial?['answers']))
      TextEditingController(text: '${a['answer_text']}'),
  ];
  late final _correct = <bool>[
    for (final a in teacherList(widget.initial?['answers']))
      a['is_correct'] == true,
  ];
  final List<TextEditingController> _removed = [];
  @override
  void initState() {
    super.initState();
    if (_answers.isEmpty) {
      _answers.addAll([TextEditingController(), TextEditingController()]);
      _correct.addAll([true, false]);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _question,
      _explanation,
      _points,
      ..._answers,
      ..._removed,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validateAnswers(AppLocalizations l10n) {
    if (_type == 'essay') return null;
    if (_answers.isEmpty || _answers.any((a) => a.text.trim().isEmpty)) {
      return l10n.teacherQuestionAnswersRequired;
    }
    final count = _correct.where((c) => c).length;
    if (['single_choice', 'true_false'].contains(_type) && count != 1) {
      return l10n.teacherQuestionExactlyOneCorrect;
    }
    if (_type == 'true_false' && _answers.length != 2) {
      return l10n.teacherQuestionTrueFalseTwo;
    }
    if (_type == 'multiple_choice' && count < 1) {
      return l10n.teacherQuestionAtLeastOneCorrect;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CourseFormPage(
      title: widget.initial == null
          ? l10n.teacherQuizAddQuestion
          : l10n.teacherQuizEditQuestion,
      fields: [
        courseField(
          _question,
          l10n.teacherQuestionField,
          required: true,
          lines: 3,
        ),
        DropdownButtonFormField<String>(
          initialValue: _type,
          decoration: InputDecoration(labelText: l10n.teacherQuestionTypeField),
          items: teacherQuestionTypeKeys
              .map(
                (type) => DropdownMenuItem(
                  value: type,
                  child: Text(teacherQuestionTypeName(l10n, type)!),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => _type = v!),
        ),
        courseField(
          _points,
          l10n.teacherQuestionPoints,
          keyboard: TextInputType.number,
          validator: (v) {
            final n = double.tryParse(v ?? '');
            return n != null && n.isFinite && n > 0
                ? null
                : l10n.teacherQuestionPointsPositive;
          },
        ),
        if (_type == 'essay') Text(l10n.teacherQuestionEssayNote),
        if (_type != 'essay') ...[
          Text(
            _type == 'fill_blank'
                ? l10n.teacherQuestionAcceptedAnswers
                : l10n.teacherQuestionMarkCorrect,
          ),
          for (var i = 0; i < _answers.length; i++)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_type != 'fill_blank')
                  Checkbox(
                    value: _correct[i],
                    onChanged: (v) => setState(() => _correct[i] = v ?? false),
                  ),
                Expanded(
                  child: courseField(
                    _answers[i],
                    l10n.teacherQuestionAnswer(i + 1),
                    required: true,
                  ),
                ),
                IconButton(
                  tooltip: l10n.teacherQuestionDeleteAnswer(i + 1),
                  onPressed: () => setState(() {
                    _removed.add(_answers.removeAt(i));
                    _correct.removeAt(i);
                  }),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          TextButton.icon(
            onPressed: () => setState(() {
              _answers.add(TextEditingController());
              _correct.add(false);
            }),
            icon: const Icon(Icons.add),
            label: Text(l10n.teacherQuestionAddAnswer),
          ),
          FormField<void>(
            validator: (_) => _validateAnswers(l10n),
            builder: (field) => field.hasError
                ? Text(
                    field.errorText!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
        courseField(_explanation, l10n.teacherQuestionExplanation, lines: 3),
      ],
      onSave: () {
        final data = {
          'question_text': _question.text,
          'question_type': _type,
          'points': double.parse(_points.text),
          'explanation': _explanation.text,
          if (widget.initial == null) 'display_order': widget.order,
          'answers': _type == 'essay'
              ? <Map<String, dynamic>>[]
              : [
                  for (var i = 0; i < _answers.length; i++)
                    {
                      'answer_text': _answers[i].text,
                      'is_correct': _type == 'fill_blank' || _correct[i],
                      'display_order': i,
                    },
                ],
        };
        return teacherRepo<TeacherCourseContentRepository>(
          widget.api,
          TeacherCourseContentRepositoryImpl.new,
        ).saveQuestion(
          widget.quizId,
          data,
          questionId: widget.initial?['id']?.toString(),
        );
      },
    );
  }
}
