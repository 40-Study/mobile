import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/grade_rules.dart';
import 'package:study/features/teacher/data/teacher_api.dart';

class TeacherGradeStudentRow extends StatelessWidget {
  const TeacherGradeStudentRow({
    super.key,
    required this.student,
    required this.columnId,
    required this.selectedColumn,
    required this.columns,
    required this.height,
    required this.canWrite,
    required this.busy,
    required this.uncertain,
    required this.draft,
    required this.onDraftChanged,
    required this.onEditGrade,
    required this.canEnterScore,
    required this.error,
    required this.conflict,
    required this.retry,
    required this.onDiscardDraft,
  });

  final Map<String, dynamic> student;
  final Map<String, dynamic>? selectedColumn;
  final List<Map<String, dynamic>> columns;
  final double height;
  final bool canWrite, canEnterScore, busy, uncertain, conflict, retry;
  final String? error, columnId;
  final String draft;
  final ValueChanged<String> onDraftChanged;
  final ValueChanged<Map<String, dynamic>> onEditGrade;
  final VoidCallback onDiscardDraft;

  @override
  Widget build(BuildContext context) {
    final grades = teacherList(student['grades']);
    final theme = Theme.of(context);
    return Row(
      children: [
        for (final column in columns)
          Container(
            width: 120,
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: AlignmentDirectional.centerStart,
            decoration: BoxDecoration(
              color: identical(column, selectedColumn)
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.surfaceContainerLowest,
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: _score(context, column, grades),
          ),
      ],
    );
  }

  Widget _score(
    BuildContext context,
    Map<String, dynamic> column,
    List<Map<String, dynamic>> grades,
  ) {
    final grade = grades
        .where(
          (grade) =>
              grade['title'] == column['name'] &&
              grade['grade_type'] == column['grade_type'],
        )
        .skip(column['occurrence'] as int? ?? 0)
        .firstOrNull;
    final selected = identical(column, selectedColumn);
    if (selected &&
        draft.isNotEmpty &&
        (conflict || grade != null || !canEnterScore)) {
      return TextButton(
        onPressed: busy || uncertain ? null : onDiscardDraft,
        child: Text(
          'Bỏ nháp ($draft)',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }
    if (grade != null) {
      final feedback = '${grade['feedback'] ?? ''}'.trim();
      return Tooltip(
        message: feedback.isEmpty ? '${column['name']}' : feedback,
        child: Row(
          children: [
            Expanded(
              child: Text(
                '${grade['score'] ?? '—'} / ${grade['max_score'] ?? '—'}'
                    .replaceAll('.', ','),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            if (canWrite)
              IconButton(
                tooltip: 'Sửa điểm ${grade['title'] ?? ''}',
                onPressed: busy || uncertain ? null : () => onEditGrade(grade),
                icon: const Icon(Icons.edit_outlined, size: 18),
              ),
          ],
        ),
      );
    }
    if (!selected || !canWrite || !canEnterScore || conflict)
      return const Text('—');
    return TextFormField(
      key: ValueKey((student['student_id'], columnId)),
      initialValue: draft,
      enabled: !busy && !uncertain,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        hintText: 'Nhập',
        isDense: true,
        suffixText: '/${column['max_score']}',
        errorText: error ?? (retry ? 'Chưa thấy điểm đã lưu' : null),
        errorMaxLines: 2,
      ),
      onChanged: onDraftChanged,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) => value == null || value.trim().isEmpty
          ? null
          : teacherScoreError(value, column['max_score']),
    );
  }
}
