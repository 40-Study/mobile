import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/gradebook/teacher_grade_columns_cubit.dart';
import 'package:study/features/teacher/data/grade_rules.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_gradebook_screen.dart'
    show teacherGradeTypeLabel;
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';
import 'package:study/features/teacher/presentation/classes/tools/widgets/final_grades.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

Future<bool> teacherGradeColumnForm(
  BuildContext context,
  TeacherApi api,
  String classId, [
  Map<String, dynamic>? column,
]) async {
  final repo = teacherRepo<TeacherGradebookRepository>(
    api,
    TeacherGradebookRepositoryImpl.new,
  );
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
    submit: (v) => repo.saveGradeColumn(classId, {
      'name': v[nameLabel],
      'grade_type': v[typeLabel],
      'max_score': num.parse(v[maxLabel]!),
      'weight': num.parse(v[weightLabel]!),
    }, columnId: column == null ? null : '${column['id']}'),
  );
}

class TeacherGradeColumnsScreen extends StatelessWidget {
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
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherGradeColumnsCubit(
      gradebook: teacherRepo<TeacherGradebookRepository>(
        api,
        TeacherGradebookRepositoryImpl.new,
      ),
      classId: classId,
    )..load(),
    child: BlocBuilder<TeacherGradeColumnsCubit, TeacherGradeColumnsState>(
      builder: (context, state) =>
          _GradeColumnsView(screen: this, state: state),
    ),
  );
}

class _GradeColumnsView extends StatelessWidget {
  const _GradeColumnsView({required this.screen, required this.state});
  final TeacherGradeColumnsScreen screen;
  final TeacherGradeColumnsState state;

  bool get busy => state.busy;
  bool get _canWrite => screen.canWrite;

  Future<void> edit(
    BuildContext context, [
    Map<String, dynamic>? column,
  ]) async {
    final cubit = context.read<TeacherGradeColumnsCubit>();
    final saved = await teacherGradeColumnForm(
      context,
      screen.api,
      screen.classId,
      column,
    );
    if (saved) await cubit.refresh();
  }

  Future<void> change(BuildContext context, String action, int index) async {
    final columns = state.data ?? const <Map<String, dynamic>>[];
    if (busy || !_canWrite || index >= columns.length) return;
    final cubit = context.read<TeacherGradeColumnsCubit>();
    final column = columns[index];
    final l10n = AppLocalizations.of(context)!;
    if (action == 'edit') {
      await edit(context, column);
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
    if (!context.mounted) return;
    final result = action == 'delete'
        ? await cubit.delete(column)
        : await cubit.move(index, up: action == 'up');
    if (result == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.when(
            success: (_) => l10n.teacherGradeColumnUpdated,
            failure: (f) => teacherFailureMessage(f, l10n: l10n),
          ),
        ),
      ),
    );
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
            child: TeacherLoadView<List<Map<String, dynamic>>>(
              state: state.load,
              onRetry: context.read<TeacherGradeColumnsCubit>().load,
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
                      if (_canWrite)
                        TeacherAddRow(
                          label: l10n.teacherGradeAddColumn,
                          onTap: busy ? null : () => edit(context),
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
                            api: screen.api,
                            classId: screen.classId,
                            canWrite: _canWrite,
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
      onTap: _canWrite && !busy ? () => edit(context, column) : null,
      trailing: _canWrite
          ? PopupMenuButton<String>(
              tooltip: l10n.teacherGradeColumnActions('${column['name']}'),
              enabled: !busy,
              icon: const Icon(Icons.more_horiz_rounded),
              onSelected: (action) => change(context, action, index),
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
