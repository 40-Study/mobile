import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/bloc/gradebook/teacher_final_grades_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/widgets/final_grade_edit_sheet.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Điểm tổng kết: tính lại / chốt (chốt = tính lại + finalize); chốt xong BE khoá
/// sửa điểm/cột (409 GRADES_FINALIZED). Bấm dòng sửa tay điểm chữ/GPA, tính
/// lại/chốt giữ điểm sửa tay.
class TeacherFinalGrades extends StatelessWidget {
  const TeacherFinalGrades({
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
    create: (_) => TeacherFinalGradesCubit(
      gradebook: teacherRepo<TeacherGradebookRepository>(
        api,
        TeacherGradebookRepositoryImpl.new,
      ),
      classId: classId,
    )..load(),
    child: BlocBuilder<TeacherFinalGradesCubit, TeacherFinalGradesState>(
      builder: (context, state) => _FinalGradesView(screen: this, state: state),
    ),
  );
}

class _FinalGradesView extends StatelessWidget {
  const _FinalGradesView({required this.screen, required this.state});
  final TeacherFinalGrades screen;
  final TeacherFinalGradesState state;

  bool get busy => state.busy;

  Future<void> action(BuildContext context, String action) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<TeacherFinalGradesCubit>();
    final ok = await teacherConfirmSheet(
      context,
      title: action == 'calculate'
          ? l10n.teacherFinalCalculate
          : l10n.teacherFinalFinalize,
      message: action == 'calculate'
          ? l10n.teacherFinalRecalculateConfirm
          : l10n.teacherGradeFinalizeMessage,
      confirmLabel: l10n.confirm,
      cancelLabel: l10n.cancel,
    );
    if (!ok || !context.mounted) return;
    final failure = (await cubit.compute(
      finalize: action == 'finalize',
    ))?.errorOrNull;
    if (failure != null && context.mounted) {
      teacherClassSnack(context, teacherFailureMessage(failure, l10n: l10n));
    }
  }

  // Sheet sửa điểm chữ/GPA/ghi chú; đã chốt hoặc không có quyền thì chỉ xem
  Future<void> _edit(
    BuildContext context,
    Map<String, dynamic> r, {
    required bool readOnly,
  }) async {
    final cubit = context.read<TeacherFinalGradesCubit>();
    final saved = await showTeacherFinalGradeSheet(
      context,
      api: screen.api,
      classId: screen.classId,
      row: r,
      readOnly: readOnly,
    );
    if (saved) await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canWrite = screen.canWrite;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherFinalTitle)),
      body: TeacherLoadView<TeacherFinalGradesData>(
        state: state.load,
        onRetry: context.read<TeacherFinalGradesCubit>().load,
        builder: (context, data) {
          final rows = data.rows;
          final noColumns = data.columnCount == 0;
          final finalized = data.finalizedAt;
          return ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
            children: [
              if (busy) const LinearProgressIndicator(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  0,
                ),
                child: TeacherStatus(
                  finalized == null
                      ? l10n.teacherFinalNotFinalized
                      : l10n.teacherFinalFinalizedAt(
                          DateFormat('dd/MM/yyyy').format(finalized.toLocal()),
                        ),
                  tone: finalized == null
                      ? TeacherTone.neutral
                      : TeacherTone.success,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  0,
                ),
                child: Text(
                  l10n.teacherFinalExplain,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (canWrite && noColumns)
                TeacherNote(
                  text: l10n.teacherFinalNeedColumns,
                  tone: TeacherTone.warning,
                  icon: Icons.info_outline_rounded,
                ),
              if (canWrite)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    0,
                  ),
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      OutlinedButton(
                        key: const Key('teacher_final_calculate'),
                        onPressed: busy || noColumns
                            ? null
                            : () => action(context, 'calculate'),
                        child: Text(l10n.teacherFinalCalculate),
                      ),
                      OutlinedButton(
                        key: const Key('teacher_final_finalize'),
                        onPressed: busy || noColumns || rows.isEmpty
                            ? null
                            : () => action(context, 'finalize'),
                        child: Text(l10n.teacherFinalFinalize),
                      ),
                    ],
                  ),
                ),
              if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(l10n.teacherFinalEmpty),
                )
              else
                TeacherSection(
                  children: [
                    for (final r in rows)
                      Builder(
                        builder: (context) {
                          final summary = teacherFinalRowSummary(r, l10n);
                          final letter = '${r['letter_grade'] ?? ''}'.trim();
                          return AppListRow(
                            key: Key('teacher_final_row_${r['id']}'),
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            title: '${r['student_name'] ?? ''}',
                            subtitle: [
                              summary.text,
                              if (summary.overridden)
                                l10n.teacherFinalOverrideManual,
                            ].join(' · '),
                            trailing: Text(
                              letter.isEmpty ? '–' : letter,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            showChevron: true,
                            onTap: busy
                                ? null
                                : () => _edit(
                                    context,
                                    r,
                                    readOnly: !canWrite || finalized != null,
                                  ),
                          );
                        },
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}
