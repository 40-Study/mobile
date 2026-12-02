import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_submission_detail.dart';
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Bài nộp (mỗi dòng một lần nộp, lọc Tất cả/Muộn/Chưa chấm) hoặc testcase của bài.
class TeacherAssignmentRecords extends StatefulWidget {
  const TeacherAssignmentRecords({
    super.key,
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
  int _filter = 0;

  Future<void> _addTest() async {
    final l10n = AppLocalizations.of(context)!;
    final hiddenLabel = l10n.teacherTestcaseFieldHidden;
    final inputLabel = l10n.teacherTestcaseFieldInput;
    final outputLabel = l10n.teacherTestcaseFieldExpectedOutput;
    final saved = await teacherToolForm(
      context,
      title: l10n.teacherTestcaseNew,
      choices: {
        hiddenLabel: {
          'true': l10n.teacherTestcaseHidden,
          'false': l10n.teacherTestcasePublic,
        },
      },
      fields: {inputLabel: '', outputLabel: '', hiddenLabel: 'true'},
      multilineFields: {inputLabel, outputLabel},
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
  }

  Future<void> _deleteTest(Map<String, dynamic> row) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await teacherConfirmSheet(
      context,
      title: l10n.teacherTestcaseDeleteConfirm,
      confirmLabel: l10n.teacherTestcaseDelete,
      cancelLabel: l10n.cancel,
      danger: true,
    );
    if (!ok || !mounted || busy) return;
    setState(() => busy = true);
    try {
      await widget.api.delete(
        '/assignments/${widget.id}/testcases/${row['id']}',
      );
      if (mounted) setState(() => revision++);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(teacherErrorMessage(e, l10n: l10n))),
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
      appBar: AppBar(
        title: Text(
          widget.tests
              ? l10n.teacherAssignmentTestcases
              : l10n.teacherAssignmentSubmissions,
        ),
        actions: [
          if (widget.tests && widget.canWrite)
            IconButton(
              tooltip: l10n.teacherTestcaseAdd,
              icon: const Icon(Icons.add),
              onPressed: busy ? null : _addTest,
            ),
        ],
      ),
      body: TeacherAsyncView<List<Map<String, dynamic>>>(
        refreshToken: revision,
        load: () => toolPages(
          widget.api,
          widget.tests
              ? '/assignments/${widget.id}/testcases'
              : '/submissions/assignment/${widget.id}',
        ),
        builder: (context, rows) =>
            widget.tests ? _tests(context, rows) : _submissions(context, rows),
      ),
    );
  }

  Widget _tests(BuildContext context, List<Map<String, dynamic>> rows) {
    final l10n = AppLocalizations.of(context)!;
    if (rows.isEmpty) {
      return AppStateView(
        icon: Icons.rule_rounded,
        title: l10n.teacherTestcaseEmpty,
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        TeacherSection(
          children: [
            for (var i = 0; i < rows.length; i++)
              AppListRow(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                title:
                    '${l10n.teacherTestcaseTitle(i + 1)} · ${rows[i]['is_hidden'] == true ? l10n.teacherTestcaseHidden : l10n.teacherTestcasePublic}',
                subtitle: l10n.teacherTestcaseInputOutput(
                  '${rows[i]['input']}',
                  '${rows[i]['expected_output'] ?? l10n.teacherTestcaseOutputNotProvided}',
                ),
                trailing: widget.canWrite
                    ? IconButton(
                        tooltip: l10n.teacherTestcaseDelete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: busy ? null : () => _deleteTest(rows[i]),
                      )
                    : null,
              ),
          ],
        ),
      ],
    );
  }

  Widget _submissions(BuildContext context, List<Map<String, dynamic>> rows) {
    final l10n = AppLocalizations.of(context)!;
    final all = rows.map(TeacherSubmission.new).toList()
      ..sort(
        (a, b) =>
            (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
      );
    if (all.isEmpty) {
      return AppStateView(
        icon: Icons.inbox_outlined,
        title: l10n.teacherSubmissionEmpty,
      );
    }
    final attempts = teacherSubmissionAttempts(all);
    final shown = switch (_filter) {
      1 => all.where((s) => s.late).toList(),
      2 => all.where((s) => s.pending).toList(),
      _ => all,
    };
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        TeacherFilterChips(
          labels: [
            l10n.all,
            l10n.teacherSubmissionLate,
            l10n.teacherSubmissionUngraded,
          ],
          selected: _filter,
          onSelected: (i) => setState(() => _filter = i),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          child: Text(
            l10n.teacherSubmissionPerAttempt,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        TeacherSection(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            0,
          ),
          children: [
            for (final s in shown)
              TeacherSubmissionRow(
                submission: s,
                attempt: attempts[s.id] ?? 1,
                onTap: () => teacherPush<void>(
                  context,
                  TeacherSubmissionDetail(
                    api: widget.api,
                    submissionId: s.id,
                    attempt: attempts[s.id],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
