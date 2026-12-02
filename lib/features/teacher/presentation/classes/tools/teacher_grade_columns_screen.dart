import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/grade_rules.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_gradebook_screen.dart'
    show teacherGradeTypeLabel;
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';
import 'package:study/features/teacher/presentation/classes/tools/widgets/final_grades.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

Future<bool> teacherGradeColumnForm(
  BuildContext context,
  TeacherApi api,
  String classId, [
  Map<String, dynamic>? column,
]) async {
  final path = '/classes/$classId';
  final l10n = AppLocalizations.of(context)!;
  final nameLabel = l10n.teacherGradeFieldColumnName;
  final typeLabel = l10n.teacherGradeFieldType;
  final maxLabel = l10n.teacherGradeFieldMaxScore;
  final weightLabel = l10n.teacherGradeFieldWeight;
  return teacherToolForm(
    context,
    title: column == null
        ? l10n.teacherGradeColumnAdd
        : l10n.teacherGradeColumnEditTitle,
    choices: {
      typeLabel: {
        'assignment': l10n.teacherGradeTypeAssignment,
        'quiz': l10n.teacherGradeTypeQuiz,
        'midterm': l10n.teacherGradeTypeMidterm,
        'final': l10n.teacherGradeTypeFinal,
        'attendance': l10n.teacherGradeTypeAttendance,
        'participation': l10n.teacherGradeTypeParticipation,
        'project': l10n.teacherGradeTypeProject,
        'other': l10n.teacherGradeTypeOther,
      },
    },
    fields: {
      nameLabel: '${column?['name'] ?? ''}',
      typeLabel: '${column?['grade_type'] ?? 'assignment'}',
      maxLabel: '${column?['max_score'] ?? 10}',
      weightLabel: '${column?['weight'] ?? 1}',
    },
    validate: (v) {
      final max = num.tryParse(v[maxLabel]!),
          weight = num.tryParse(v[weightLabel]!);
      if (v[nameLabel]!.isEmpty || v[nameLabel]!.length > 100) {
        return l10n.teacherGradeColumnNameInvalid;
      }
      if (!teacherGradeTypes.contains(v[typeLabel])) {
        return l10n.teacherGradeTypeInvalid(teacherGradeTypes.join(', '));
      }
      if (max == null ||
          !max.isFinite ||
          max <= 0 ||
          weight == null ||
          !weight.isFinite ||
          weight <= 0 ||
          weight > 1) {
        return l10n.teacherGradeScaleInvalid;
      }
      return null;
    },
    save: (v) async {
      final data = {
        'name': v[nameLabel],
        'grade_type': v[typeLabel],
        'max_score': num.parse(v[maxLabel]!),
        'weight': num.parse(v[weightLabel]!),
      };
      if (column == null) {
        await api.post('$path/grade-columns', data: data);
      } else {
        await api.put('$path/grade-columns/${column['id']}', data: data);
      }
    },
  );
}

class TeacherGradeColumnsScreen extends StatefulWidget {
  const TeacherGradeColumnsScreen({
    super.key,
    required this.api,
    required this.classId,
    required this.canWrite,
  });
  final TeacherApi api;
  final String classId;
  final bool canWrite;
  @override
  State<TeacherGradeColumnsScreen> createState() =>
      _TeacherGradeColumnsScreenState();
}

class _TeacherGradeColumnsScreenState extends State<TeacherGradeColumnsScreen> {
  int revision = 0;
  bool busy = false;
  String get path => '/classes/${widget.classId}/grade-columns';
  Future<void> edit([Map<String, dynamic>? column]) async {
    final saved = await teacherGradeColumnForm(
      context,
      widget.api,
      widget.classId,
      column,
    );
    if (saved && mounted) setState(() => revision++);
  }

  Future<void> change(
    String action,
    int index,
    List<Map<String, dynamic>> columns,
  ) async {
    if (busy || !widget.canWrite) return;
    final column = columns[index];
    final l10n = AppLocalizations.of(context)!;
    if (action == 'edit') {
      await edit(column);
      return;
    }
    if (action == 'delete' &&
        !await teacherConfirmSheet(
          context,
          title: l10n.teacherGradeColumnDelete,
          message: l10n.teacherGradeColumnDeleteConfirm('${column['name']}'),
          confirmLabel: l10n.confirm,
          cancelLabel: l10n.cancel,
          danger: true,
        )) {
      return;
    }
    if (!mounted) return;
    setState(() => busy = true);
    try {
      if (action == 'delete') {
        await widget.api.delete('$path/${column['id']}');
      } else {
        final ids = columns.map((c) => '${c['id']}').toList();
        final target = action == 'up' ? index - 1 : index + 1;
        if (target < 0 || target >= ids.length) return;
        ids[index] = ids[target];
        ids[target] = '${column['id']}';
        await widget.api.put('$path/reorder', data: {'column_ids': ids});
      }
      if (mounted) {
        setState(() => revision++);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.teacherGradeColumnUpdated)));
      }
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              teacherErrorMessage(error, l10n: AppLocalizations.of(context)),
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherGradeColumnsTitle)),
      body: Column(
        children: [
          if (busy) const LinearProgressIndicator(),
          Expanded(
            child: TeacherAsyncView<List<Map<String, dynamic>>>(
              key: ValueKey(revision),
              load: () async => teacherList(await widget.api.get(path)),
              builder: (context, columns) => ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                children: [
                  TeacherSection(
                    children: [
                      if (columns.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          child: Text(l10n.teacherGradeColumnsEmpty),
                        ),
                      for (var index = 0; index < columns.length; index++)
                        _row(context, columns, index),
                      if (widget.canWrite)
                        TeacherAddRow(
                          label: l10n.teacherGradeAddColumn,
                          onTap: busy ? null : edit,
                        ),
                    ],
                  ),
                  TeacherSection(
                    title: l10n.teacherGradeSummary,
                    children: [
                      AppListRow(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        title: l10n.teacherGradeFinalRow,
                        subtitle: l10n.teacherGradeFinalRowSub,
                        showChevron: true,
                        onTap: () => teacherPush<void>(
                          context,
                          TeacherFinalGrades(
                            api: widget.api,
                            classId: widget.classId,
                            canWrite: widget.canWrite,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Chạm dòng = sửa; ⋯ = đổi thứ tự / xoá
  Widget _row(
    BuildContext context,
    List<Map<String, dynamic>> columns,
    int index,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final column = columns[index];
    return AppListRow(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      title: '${column['name']}',
      subtitle: [
        l10n.teacherGradeColumnSub(
          teacherGradeTypeLabel(l10n, column['grade_type']),
          '${column['weight']}',
        ),
        '/${column['max_score']}',
      ].join(' · '),
      onTap: widget.canWrite && !busy ? () => edit(column) : null,
      trailing: widget.canWrite
          ? PopupMenuButton<String>(
              tooltip: l10n.teacherGradeColumnActions('${column['name']}'),
              enabled: !busy,
              icon: const Icon(Icons.more_horiz_rounded),
              onSelected: (action) => change(action, index, columns),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Text(l10n.teacherGradeColumnEdit),
                ),
                PopupMenuItem(
                  value: 'up',
                  enabled: index > 0,
                  child: Text(l10n.teacherGradeColumnMoveUp),
                ),
                PopupMenuItem(
                  value: 'down',
                  enabled: index < columns.length - 1,
                  child: Text(l10n.teacherGradeColumnMoveDown),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(l10n.teacherGradeColumnDelete),
                ),
              ],
            )
          : null,
    );
  }
}
