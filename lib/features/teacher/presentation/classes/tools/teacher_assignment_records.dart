import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import '../../../data/teacher_api.dart';
import '../../widgets/teacher_widgets.dart';
import 'tool_form.dart';

class TeacherAssignmentRecords extends StatefulWidget {
  const TeacherAssignmentRecords({
    required this.api,
    required this.id,
    required this.tests,
    required this.canWrite,
  });
  final TeacherApi api;
  final String id;
  final bool tests, canWrite;
  @override
  State<TeacherAssignmentRecords> createState() =>
      _TeacherAssignmentRecordsState();
}

class _TeacherAssignmentRecordsState extends State<TeacherAssignmentRecords> {
  int revision = 0;
  bool busy = false;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hiddenLabel = l10n.teacherTestcaseFieldHidden;
    final inputLabel = l10n.teacherTestcaseFieldInput;
    final outputLabel = l10n.teacherTestcaseFieldExpectedOutput;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.tests
              ? l10n.teacherAssignmentTestcases
              : l10n.teacherAssignmentSubmissionList,
        ),
        actions: [
          if (widget.tests && widget.canWrite)
            IconButton(
              tooltip: l10n.teacherTestcaseAdd,
              icon: const Icon(Icons.add),
              onPressed: () async {
                final saved = await teacherToolForm(
                  context,
                  title: l10n.teacherTestcaseNew,
                  choices: {
                    hiddenLabel: {
                      'true': l10n.teacherTestcaseHidden,
                      'false': l10n.teacherTestcasePublic,
                    },
                  },
                  fields: {
                    inputLabel: '',
                    outputLabel: '',
                    hiddenLabel: 'true',
                  },
                  validate: (v) =>
                      v[inputLabel]!.isEmpty ||
                          v[outputLabel]!.isEmpty ||
                          !['true', 'false'].contains(v[hiddenLabel])
                      ? l10n.teacherTestcaseInvalid
                      : null,
                  save: (v) async {
                    await widget.api.post(
                      '/assignments/${widget.id}/testcases',
                      data: {
                        'input': v[inputLabel],
                        'expected_output': v[outputLabel],
                        'is_hidden': v[hiddenLabel] == 'true',
                        'display_order': 0,
                      },
                    );
                  },
                );
                if (saved && mounted) setState(() => revision++);
              },
            ),
        ],
      ),
      body: TeacherAsyncView<List<Map<String, dynamic>>>(
        key: ValueKey(revision),
        load: () => toolPages(
          widget.api,
          widget.tests
              ? '/assignments/${widget.id}/testcases'
              : '/submissions/assignment/${widget.id}',
        ),
        builder: (context, rows) => rows.isEmpty
            ? Center(
                child: Text(
                  widget.tests
                      ? l10n.teacherTestcaseEmpty
                      : l10n.teacherSubmissionEmpty,
                ),
              )
            : ListView.separated(
                itemCount: rows.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, i) {
                  final row = rows[i];
                  final user = teacherMap(row['user']);
                  return ListTile(
                    title: Text(
                      widget.tests
                          ? '${l10n.teacherTestcaseTitle(i + 1)} · ${row['is_hidden'] == true ? l10n.teacherTestcaseHidden : l10n.teacherTestcasePublic}'
                          : '${user['full_name'] ?? user['username'] ?? row['user_id']} · ${row['verdict']}',
                    ),
                    subtitle: Text(
                      widget.tests
                          ? l10n.teacherTestcaseInputOutput(
                              '${row['input']}',
                              '${row['expected_output'] ?? l10n.teacherTestcaseOutputNotProvided}',
                            )
                          : l10n.teacherSubmissionSummary(
                              '${row['language']}',
                              '${row['test_cases_passed']}',
                              '${row['total_test_cases']}',
                              '${row['created_at']}',
                            ),
                    ),
                    onTap: widget.tests
                        ? null
                        : () => showDialog<void>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(l10n.teacherSubmissionReadOnlyTitle),
                              content: SingleChildScrollView(
                                child: SelectableText(
                                  '${l10n.teacherSubmissionDetail('${row['verdict']}', '${row['score']}', '${row['execution_time']}', '${row['memory_used']}')}\n\n${row['code'] ?? ''}',
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(l10n.close),
                                ),
                              ],
                            ),
                          ),
                    trailing: widget.tests && widget.canWrite
                        ? IconButton(
                            tooltip: l10n.teacherTestcaseDelete,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: busy
                                ? null
                                : () async {
                                    if (!await teacherToolConfirm(
                                      context,
                                      l10n.teacherTestcaseDeleteConfirm,
                                    )) {
                                      return;
                                    }
                                    if (!mounted) return;
                                    setState(() => busy = true);
                                    try {
                                      await widget.api.delete(
                                        '/assignments/${widget.id}/testcases/${row['id']}',
                                      );
                                      if (mounted) setState(() => revision++);
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              l10n.teacherDeleteFailed('$e'),
                                            ),
                                          ),
                                        );
                                      }
                                    } finally {
                                      if (mounted) setState(() => busy = false);
                                    }
                                  },
                          )
                        : null,
                  );
                },
              ),
      ),
    );
  }
}
