import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:study/theme/app_spacing.dart';
import '../../../data/teacher_api.dart';
import '../../../data/grade_rules.dart';
import '../../widgets/teacher_widgets.dart';
import 'tool_form.dart';

Future<bool> teacherGradeColumnForm(
  BuildContext context,
  TeacherApi api,
  String classId, [
  Map<String, dynamic>? column,
]) async {
  final path = '/classes/$classId';
  return teacherToolForm(
    context,
    title: column == null
        ? context.l10n.teacherGradeColumnAdd
        : context.l10n.teacherGradeColumnEditTitle,
    sectionTitles: {
      context.l10n.teacherGradeFieldColumnName: 'Thông tin cột',
      context.l10n.teacherGradeFieldMaxScore: 'Cách tính điểm',
    },
    choices: {
      context.l10n.teacherGradeFieldType: {
        'assignment': context.l10n.teacherGradeTypeAssignment,
        'quiz': context.l10n.teacherGradeTypeQuiz,
        'midterm': context.l10n.teacherGradeTypeMidterm,
        'final': context.l10n.teacherGradeTypeFinal,
        'attendance': context.l10n.teacherGradeTypeAttendance,
        'participation': context.l10n.teacherGradeTypeParticipation,
        'project': context.l10n.teacherGradeTypeProject,
        'other': context.l10n.teacherGradeTypeOther,
      },
    },
    fields: {
      context.l10n.teacherGradeFieldColumnName: '${column?['name'] ?? ''}',
      context.l10n.teacherGradeFieldType:
          '${column?['grade_type'] ?? 'assignment'}',
      context.l10n.teacherGradeFieldMaxScore: '${column?['max_score'] ?? 10}',
      context.l10n.teacherGradeFieldWeight: '${column?['weight'] ?? 1}',
    },
    validate: (v) {
      final max = num.tryParse(v[context.l10n.teacherGradeFieldMaxScore]!),
          weight = num.tryParse(v[context.l10n.teacherGradeFieldWeight]!);
      if (v[context.l10n.teacherGradeFieldColumnName]!.isEmpty ||
          v[context.l10n.teacherGradeFieldColumnName]!.length > 100) {
        return context.l10n.teacherGradeColumnNameInvalid;
      }
      if (!teacherGradeTypes.contains(v[context.l10n.teacherGradeFieldType])) {
        return context.l10n.teacherGradeTypeInvalid(
          '${teacherGradeTypes.join(', ')}',
        );
      }
      if (max == null ||
          !max.isFinite ||
          max <= 0 ||
          weight == null ||
          !weight.isFinite ||
          weight <= 0 ||
          weight > 1) {
        return context.l10n.teacherGradeScaleInvalid;
      }
      return null;
    },
    save: (v) async {
      final data = {
        'name': v[context.l10n.teacherGradeFieldColumnName],
        'grade_type': v[context.l10n.teacherGradeFieldType],
        'max_score': num.parse(v[context.l10n.teacherGradeFieldMaxScore]!),
        'weight': num.parse(v[context.l10n.teacherGradeFieldWeight]!),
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
    if (action == 'edit') {
      await edit(column);
      return;
    }
    if (action == 'delete' &&
        !await teacherToolConfirm(
          context,
          context.l10n.teacherGradeColumnDeleteConfirm('${column['name']}'),
        ))
      return;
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.teacherGradeColumnUpdated)),
        );
      }
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(teacherErrorMessage(error))));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.teacherGradeManageColumns),
      actions: [
        if (widget.canWrite)
          IconButton(
            tooltip: context.l10n.teacherGradeColumnAdd,
            onPressed: busy ? null : edit,
            icon: const Icon(Icons.add),
          ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: EdgeInsets.all(AppSpacing.screenPadding),
          child: Text(
            'Thang điểm và trọng số của cột áp dụng cho điểm nhập mới.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        if (busy) const LinearProgressIndicator(),
        Expanded(
          child: TeacherAsyncView<List<Map<String, dynamic>>>(
            key: ValueKey(revision),
            load: () async => teacherList(await widget.api.get(path)),
            builder: (context, columns) => columns.isEmpty
                ? Center(
                    child: Text(
                      widget.canWrite
                          ? context.l10n.teacherGradeColumnsEmpty
                          : 'Chưa có cột điểm.',
                    ),
                  )
                : ListView(
                    padding: AppSpacing.paddingHorizontalLg,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          dataRowMaxHeight: double.infinity,
                          columns: [
                            DataColumn(
                              label: Text(
                                context.l10n.teacherGradeColumnsTitle,
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                context.l10n.teacherGradeFieldMaxScore,
                              ),
                              numeric: true,
                            ),
                            const DataColumn(
                              label: Text('Trọng số'),
                              numeric: true,
                            ),
                            if (widget.canWrite)
                              DataColumn(
                                label: Text(context.l10n.teacherOutlineActions),
                              ),
                          ],
                          rows: [
                            for (final (index, column) in columns.indexed)
                              DataRow(
                                cells: [
                                  DataCell(
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 160,
                                      ),
                                      child: Text('${column['name']}'),
                                    ),
                                  ),
                                  DataCell(Text('${column['max_score']}')),
                                  DataCell(Text('${column['weight']}')),
                                  if (widget.canWrite)
                                    DataCell(
                                      PopupMenuButton<String>(
                                        tooltip: context.l10n
                                            .teacherGradeColumnActions(
                                              '${column['name']}',
                                            ),
                                        enabled: !busy,
                                        onSelected: (action) =>
                                            change(action, index, columns),
                                        itemBuilder: (_) => [
                                          PopupMenuItem(
                                            value: 'edit',
                                            child: Text(
                                              context
                                                  .l10n
                                                  .teacherGradeColumnEdit,
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value: 'up',
                                            enabled: index > 0,
                                            child: Text(
                                              context
                                                  .l10n
                                                  .teacherGradeColumnMoveUp,
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value: 'down',
                                            enabled: index < columns.length - 1,
                                            child: Text(
                                              context
                                                  .l10n
                                                  .teacherGradeColumnMoveDown,
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Text(
                                              context
                                                  .l10n
                                                  .teacherGradeColumnDelete,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    ),
  );
}
