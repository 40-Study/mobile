import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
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
        !await teacherToolConfirm(
          context,
          l10n.teacherGradeColumnDeleteConfirm('${column['name']}'),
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
      appBar: AppBar(
        title: Text(l10n.teacherGradeColumnsTitle),
        actions: [
          if (widget.canWrite)
            IconButton(
              tooltip: l10n.teacherGradeColumnAdd,
              onPressed: busy ? null : edit,
              icon: const Icon(Icons.add),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Text(l10n.teacherGradeColumnsIntro),
          ),
          if (busy) const LinearProgressIndicator(),
          Expanded(
            child: TeacherAsyncView<List<Map<String, dynamic>>>(
              key: ValueKey(revision),
              load: () async => teacherList(await widget.api.get(path)),
              builder: (context, columns) => columns.isEmpty
                  ? Center(child: Text(l10n.teacherGradeColumnsEmpty))
                  : ListView.separated(
                      itemCount: columns.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final column = columns[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenPadding,
                            vertical: AppSpacing.sm,
                          ),
                          title: Text('${column['name']}'),
                          subtitle: Text(
                            l10n.teacherGradeColumnSubtitle(
                              '${column['max_score']}',
                              '${column['weight']}',
                            ),
                          ),
                          trailing: widget.canWrite
                              ? PopupMenuButton<String>(
                                  tooltip: l10n.teacherGradeColumnActions(
                                    '${column['name']}',
                                  ),
                                  enabled: !busy,
                                  onSelected: (action) =>
                                      change(action, index, columns),
                                  itemBuilder: (_) => [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text(l10n.teacherGradeColumnEdit),
                                    ),
                                    PopupMenuItem(
                                      value: 'up',
                                      enabled: index > 0,
                                      child: Text(
                                        l10n.teacherGradeColumnMoveUp,
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'down',
                                      enabled: index < columns.length - 1,
                                      child: Text(
                                        l10n.teacherGradeColumnMoveDown,
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text(
                                        l10n.teacherGradeColumnDelete,
                                      ),
                                    ),
                                  ],
                                )
                              : null,
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
