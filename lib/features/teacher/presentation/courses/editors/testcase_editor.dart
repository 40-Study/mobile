import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/l10n/app_localizations.dart';
import '../course_form_widgets.dart';

class TeacherTestcaseEditor extends StatefulWidget {
  const TeacherTestcaseEditor({
    required this.api,
    required this.exerciseId,
    required this.order,
    required this.import,
    this.initial,
  });
  final TeacherApi api;
  final String exerciseId;
  final int order;
  final bool import;

  /// Test case đang có → chế độ sửa (PUT), [order] là vị trí 0-based để đặt tên.
  final Map<String, dynamic>? initial;
  @override
  State<TeacherTestcaseEditor> createState() => _TeacherTestcaseEditorState();
}

class _TeacherTestcaseEditorState extends State<TeacherTestcaseEditor> {
  late final _input = TextEditingController(
    text: widget.initial?['input']?.toString(),
  );
  late final _expected = TextEditingController(
    text: widget.initial?['expected_output']?.toString(),
  );
  final _json = TextEditingController();
  late bool _hidden = widget.initial?['is_hidden'] == true;
  @override
  void dispose() {
    _input.dispose();
    _expected.dispose();
    _json.dispose();
    super.dispose();
  }

  List<dynamic> _parseImport() {
    final raw = jsonDecode(_json.text);
    final items = raw is Map ? raw['test_cases'] : raw;
    if (items is! List ||
        items.isEmpty ||
        items.any(
          (item) =>
              item is! Map ||
              item['input'] is! String ||
              (item['input'] as String).isEmpty ||
              item['expected_output'] is! String ||
              (item['expected_output'] as String).isEmpty ||
              (item['is_hidden'] != null && item['is_hidden'] is! bool) ||
              (item['display_order'] != null &&
                  (item['display_order'] is! int ||
                      (item['display_order'] as int) < 0)),
        )) {
      throw const FormatException(
        'Cần mảng testcase: input/expected_output là chuỗi không trống, is_hidden là boolean, display_order là số nguyên không âm.',
      );
    }
    return items;
  }

  // PUT /exercises/:id/testcases/:testCaseId: chỉ gửi trường đã đổi
  // (BE giữ nguyên trường vắng mặt); không đổi gì thì đóng luôn.
  Future<dynamic> _update(Map<String, dynamic> initial) async {
    final body = <String, dynamic>{
      if (_input.text != '${initial['input'] ?? ''}') 'input': _input.text,
      if (_expected.text != '${initial['expected_output'] ?? ''}')
        'expected_output': _expected.text,
      if (_hidden != (initial['is_hidden'] == true)) 'is_hidden': _hidden,
    };
    if (body.isEmpty) return null;
    return widget.api.put(
      '/exercises/${widget.exerciseId}/testcases/${initial['id']}',
      data: body,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final initial = widget.initial;
    return CourseFormPage(
      title: widget.import
          ? l10n.teacherTestcaseImportTitle
          : initial != null
          ? l10n.teacherExerciseManageEditTest(widget.order + 1)
          : l10n.teacherTestcaseAdd,
      fields: [
        if (widget.import) ...[
          const SelectableText(
            '[{"input":"1 2","expected_output":"3","is_hidden":false,"display_order":0}]',
          ),
          courseField(
            _json,
            l10n.teacherTestcaseJsonField,
            lines: 12,
            validator: (_) {
              try {
                _parseImport();
                return null;
              } on Object catch (_) {
                return l10n.teacherTestcaseJsonInvalid;
              }
            },
          ),
        ] else ...[
          courseField(
            _input,
            l10n.teacherTestcaseInput,
            required: true,
            lines: 4,
          ),
          courseField(
            _expected,
            l10n.teacherTestcaseExpected,
            required: true,
            lines: 4,
          ),
          courseSwitch(
            l10n.teacherTestcaseHideField,
            _hidden,
            (v) => setState(() => _hidden = v),
            subtitle: l10n.teacherTestcaseHideHint,
          ),
        ],
      ],
      onSave: () => initial != null
          ? _update(initial)
          : widget.import
          ? widget.api.post(
              '/exercises/${widget.exerciseId}/testcases/import',
              data: {'test_cases': _parseImport()},
            )
          : widget.api.post(
              '/exercises/${widget.exerciseId}/testcases',
              data: {
                'input': _input.text,
                'expected_output': _expected.text,
                'is_hidden': _hidden,
                'display_order': widget.order,
              },
            ),
    );
  }
}
