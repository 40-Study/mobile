import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Điểm tổng kết: tính lại / chốt (chốt = tính lại + finalize); chốt xong BE khoá
/// sửa điểm/cột (409 GRADES_FINALIZED).
class TeacherFinalGrades extends StatefulWidget {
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
  State<TeacherFinalGrades> createState() => _TeacherFinalGradesState();
}

class _TeacherFinalGradesState extends State<TeacherFinalGrades> {
  int revision = 0;
  bool busy = false;

  /// Tải tổng kết + số cột điểm (0 cột thì không có gì để tính)
  Future<({List<Map<String, dynamic>> rows, int columns})> _load() async {
    final (rows, columns) = await (
      toolPages(widget.api, '/classes/${widget.classId}/final-grades'),
      widget.api.get('/classes/${widget.classId}/grade-columns'),
    ).wait;
    return (rows: rows, columns: teacherList(columns).length);
  }

  Future<void> action(String action) async {
    final l10n = AppLocalizations.of(context)!;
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
    if (!ok || !mounted || busy) return;
    setState(() => busy = true);
    try {
      final path = '/classes/${widget.classId}/final-grades';
      // Chốt luôn tính lại trước để không chốt số liệu cũ
      await widget.api.post('$path/calculate');
      if (action == 'finalize') await widget.api.post('$path/finalize');
      if (mounted) setState(() => revision++);
    } catch (e) {
      if (mounted) {
        teacherClassSnack(context, teacherErrorMessage(e, l10n: l10n));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _note(Map<String, dynamic> r) async {
    final l10n = AppLocalizations.of(context)!;
    final saved = await teacherToolForm(
      context,
      title: l10n.teacherFinalNoteTitle,
      fields: {l10n.teacherGradeFieldFeedback: '${r['notes'] ?? ''}'},
      save: (v) async {
        await widget.api.put(
          '/classes/${widget.classId}/final-grades/${r['id']}',
          data: {'notes': v[l10n.teacherGradeFieldFeedback]},
        );
      },
    );
    if (saved && mounted) setState(() => revision++);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherFinalTitle)),
      body: TeacherAsyncView<({List<Map<String, dynamic>> rows, int columns})>(
        key: ValueKey(revision),
        load: _load,
        builder: (context, data) {
          final rows = data.rows;
          final noColumns = data.columns == 0;
          final finalized = rows
              .map((r) => DateTime.tryParse('${r['finalized_at']}'))
              .nonNulls
              .fold<DateTime?>(
                null,
                (a, b) => a == null || b.isAfter(a) ? b : a,
              );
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
              if (widget.canWrite && noColumns)
                TeacherNote(
                  text: l10n.teacherFinalNeedColumns,
                  tone: TeacherTone.warning,
                  icon: Icons.info_outline_rounded,
                ),
              if (widget.canWrite)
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
                            : () => action('calculate'),
                        child: Text(l10n.teacherFinalCalculate),
                      ),
                      OutlinedButton(
                        key: const Key('teacher_final_finalize'),
                        onPressed: busy || noColumns || rows.isEmpty
                            ? null
                            : () => action('finalize'),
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
                          final avg = num.tryParse('${r['weighted_average']}');
                          final notes = '${r['notes'] ?? ''}'.trim();
                          return AppListRow(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            title: '${r['student_name'] ?? ''}',
                            subtitle: [
                              if (r['letter_grade'] != null)
                                '${r['letter_grade']}',
                              if (r['rank'] != null)
                                l10n.teacherFinalRank('${r['rank']}'),
                              if (notes.isNotEmpty) notes,
                            ].join(' · '),
                            trailing: TeacherToneText(
                              avg == null ? '–' : teacherScore(avg),
                              tone: teacherScoreTone(avg),
                            ),
                            onTap: widget.canWrite && !busy
                                ? () => _note(r)
                                : null,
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
