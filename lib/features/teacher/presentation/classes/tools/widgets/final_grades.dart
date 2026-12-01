import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import '../tool_form.dart';

class TeacherFinalGrades extends StatefulWidget {
  const TeacherFinalGrades({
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
  Future<void> action(String action) async {
    final l10n = AppLocalizations.of(context)!;
    if (!await teacherToolConfirm(
      context,
      action == 'calculate'
          ? l10n.teacherFinalRecalculateConfirm
          : l10n.teacherFinalFinalizeConfirm,
    )) {
      return;
    }
    if (!mounted || busy) return;
    setState(() => busy = true);
    try {
      await widget.api.post('/classes/${widget.classId}/final-grades/$action');
      if (mounted) setState(() => revision++);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              teacherErrorMessage(e, l10n: AppLocalizations.of(context)),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherFinalTitle)),
      body: TeacherAsyncView<List<Map<String, dynamic>>>(
        key: ValueKey(revision),
        load: () =>
            toolPages(widget.api, '/classes/${widget.classId}/final-grades'),
        builder: (context, rows) => Column(
          children: [
            if (widget.canWrite)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 12,
                  children: [
                    OutlinedButton(
                      onPressed: busy ? null : () => action('calculate'),
                      child: Text(l10n.teacherFinalCalculate),
                    ),
                    FilledButton(
                      onPressed: busy || rows.isEmpty
                          ? null
                          : () => action('finalize'),
                      child: Text(l10n.teacherFinalFinalize),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: rows.isEmpty
                  ? Center(child: Text(l10n.teacherFinalEmpty))
                  : ListView.separated(
                      itemCount: rows.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (context, i) {
                        final r = rows[i];
                        return ListTile(
                          title: Text(
                            '${r['student_name']} · ${r['weighted_average']}',
                          ),
                          subtitle: Text(
                            '${r['letter_grade'] ?? '—'} · ${r['status']} · ${l10n.teacherFinalRank('${r['rank'] ?? '—'}')}\n${r['notes'] ?? ''}\n${r['finalized_at'] == null ? l10n.teacherFinalNotFinalized : l10n.teacherFinalFinalizedAt('${r['finalized_at']}')}',
                          ),
                          isThreeLine: true,
                          trailing: widget.canWrite && !busy
                              ? IconButton(
                                  tooltip: l10n.teacherFinalEditNote,
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () async {
                                    final saved = await teacherToolForm(
                                      context,
                                      title: l10n.teacherFinalNoteTitle,
                                      fields: {
                                        l10n.teacherGradeFieldFeedback:
                                            '${r['notes'] ?? ''}',
                                      },
                                      save: (v) async {
                                        await widget.api.put(
                                          '/classes/${widget.classId}/final-grades/${r['id']}',
                                          data: {
                                            'notes':
                                                v[l10n
                                                    .teacherGradeFieldFeedback],
                                          },
                                        );
                                      },
                                    );
                                    if (saved && mounted) {
                                      setState(() => revision++);
                                    }
                                  },
                                )
                              : null,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
