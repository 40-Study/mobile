import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_submission_detail.dart';
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Bài nộp (gộp theo học sinh, lọc Tất cả/Muộn/Chưa chấm/Chưa nộp) hoặc testcase của bài.
class TeacherAssignmentRecords extends StatefulWidget {
  const TeacherAssignmentRecords({
    super.key,
    required this.api,
    required this.id,
    required this.tests,
    required this.canWrite,
    this.classId,
    this.assignmentTitle = '',
  });
  final TeacherApi api;
  final String id;
  final bool tests, canWrite;

  /// Lớp của bài: dùng để liệt kê học sinh chưa nộp.
  final String? classId;
  final String assignmentTitle;
  @override
  State<TeacherAssignmentRecords> createState() =>
      _TeacherAssignmentRecordsState();
}

class _TeacherAssignmentRecordsState extends State<TeacherAssignmentRecords> {
  // Tải bằng TeacherLoadCubit; testcase thêm/sửa/xoá gọi repository trực tiếp
  late final TeacherAssignmentRepository _repo = teacherRepo(
    widget.api,
    TeacherAssignmentRepositoryImpl.new,
  );
  late final TeacherLoadCubit<TeacherSubmissionsData> _cubit =
      TeacherLoadCubit<TeacherSubmissionsData>(
        () async => widget.tests
            ? (await _repo.testcases(
                widget.id,
              )).map((rows) => TeacherSubmissionsData(rows, null))
            : await _repo.submissions(widget.id, classId: widget.classId),
      )..load();
  bool busy = false;
  int _filter = 0;

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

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
      submit: (v) => _repo.addTestcase(widget.id, {
        'input': v[inputLabel],
        'expected_output': v[outputLabel],
        'is_hidden': v[hiddenLabel] == 'true',
        'display_order': 0,
      }),
    );
    if (saved) await _cubit.refresh();
  }

  // PUT /assignments/:id/testcases/:tcId: chỉ gửi trường đã đổi; đổi
  // input/output/ẩn thì BE chấm lại bài đã nộp nên báo trước trong form.
  Future<void> _editTest(Map<String, dynamic> row, int index) async {
    final l10n = AppLocalizations.of(context)!;
    final hiddenLabel = l10n.teacherTestcaseFieldHidden;
    final inputLabel = l10n.teacherTestcaseFieldInput;
    final outputLabel = l10n.teacherTestcaseFieldExpectedOutput;
    final input = '${row['input'] ?? ''}';
    final output = '${row['expected_output'] ?? ''}';
    final hidden = row['is_hidden'] == true;
    var changed = false;
    final saved = await teacherToolForm(
      context,
      title: l10n.teacherExerciseManageEditTest(index + 1),
      note: l10n.teacherExerciseManageRegradeNote,
      sheet: true,
      choices: {
        hiddenLabel: {
          'true': l10n.teacherTestcaseHidden,
          'false': l10n.teacherTestcasePublic,
        },
      },
      fields: {inputLabel: input, outputLabel: output, hiddenLabel: '$hidden'},
      multilineFields: {inputLabel, outputLabel},
      validate: (v) =>
          v[inputLabel]!.isEmpty ||
              v[outputLabel]!.isEmpty ||
              !['true', 'false'].contains(v[hiddenLabel])
          ? l10n.teacherTestcaseInvalid
          : null,
      submit: (v) async {
        // Form trim giá trị → so với bản gốc đã trim để không gửi nhầm
        final body = <String, dynamic>{
          if (v[inputLabel] != input.trim()) 'input': v[inputLabel],
          if (v[outputLabel] != output.trim())
            'expected_output': v[outputLabel],
          if ((v[hiddenLabel] == 'true') != hidden)
            'is_hidden': v[hiddenLabel] == 'true',
        };
        if (body.isEmpty) return const Result.success(null);
        final result = await _repo.updateTestcase(
          widget.id,
          '${row['id']}',
          body,
        );
        changed = result.isSuccess;
        return result;
      },
    );
    if (saved && changed) await _cubit.refresh();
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
    final failure = (await _repo.deleteTestcase(
      widget.id,
      '${row['id']}',
    )).errorOrNull;
    if (!mounted) return;
    setState(() => busy = false);
    if (failure == null) {
      await _cubit.refresh();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(teacherFailureMessage(failure, l10n: l10n))),
      );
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
      body:
          BlocBuilder<
            TeacherLoadCubit<TeacherSubmissionsData>,
            TeacherLoadState<TeacherSubmissionsData>
          >(
            bloc: _cubit,
            builder: (context, state) =>
                TeacherLoadView<TeacherSubmissionsData>(
                  state: state,
                  onRetry: _cubit.load,
                  builder: (context, data) => widget.tests
                      ? _tests(context, data.rows)
                      : _submissions(context, data.rows, data.roster),
                ),
          ),
    );
  }

  void _open(TeacherStudentSubmissions g, Map<String, int> attempts) {
    void open(TeacherSubmission s) => teacherPush<void>(
      context,
      TeacherSubmissionDetail(
        api: widget.api,
        submissionId: s.id,
        assignmentTitle: widget.assignmentTitle,
        attempt: attempts[s.id],
        studentName: g.studentName,
      ),
    );
    if (g.count == 1) return open(g.latest);
    // Nhiều lần nộp → chọn lần cần xem
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          children: [
            for (final s in g.attempts)
              TeacherSubmissionRow(
                submission: s,
                attempt: attempts[s.id] ?? 1,
                onTap: () {
                  Navigator.pop(sheet);
                  open(s);
                },
              ),
          ],
        ),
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
                onTap: widget.canWrite && !busy
                    ? () => _editTest(rows[i], i)
                    : null,
                trailing: widget.canWrite
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            key: Key('teacher_assignment_test_edit_$i'),
                            tooltip: l10n.teacherExerciseManageEditTest(i + 1),
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: busy
                                ? null
                                : () => _editTest(rows[i], i),
                          ),
                          IconButton(
                            tooltip: l10n.teacherTestcaseDelete,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: busy ? null : () => _deleteTest(rows[i]),
                          ),
                        ],
                      )
                    : null,
              ),
          ],
        ),
      ],
    );
  }

  Widget _submissions(
    BuildContext context,
    List<Map<String, dynamic>> rows,
    List<Map<String, dynamic>>? roster,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final all = rows.map(TeacherSubmission.new).toList();
    final groups = teacherGroupSubmissions(all);
    final missing = roster == null
        ? const <Map<String, dynamic>>[]
        : teacherStudentsWithoutSubmission(roster, groups);
    if (groups.isEmpty && missing.isEmpty) {
      return AppStateView(
        icon: Icons.inbox_outlined,
        title: l10n.teacherSubmissionEmpty,
      );
    }
    final attempts = teacherSubmissionAttempts(all);
    final shown = switch (_filter) {
      1 => groups.where((g) => g.latest.late).toList(),
      2 => groups.where((g) => g.latest.pending).toList(),
      3 => const <TeacherStudentSubmissions>[],
      _ => groups,
    };
    final showMissing = _filter == 0 || _filter == 3;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        TeacherFilterChips(
          labels: [
            l10n.all,
            l10n.teacherSubmissionLate,
            l10n.teacherSubmissionUngraded,
            if (roster != null) l10n.teacherAssignmentNotSubmittedLabel,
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
            roster == null
                ? l10n.teacherSubmissionPerStudent(groups.length)
                : l10n.teacherSubmissionPerStudentOf(
                    groups.length,
                    roster.length,
                  ),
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
            for (final g in shown)
              TeacherSubmissionRow(
                submission: g.latest,
                attempt: attempts[g.latest.id] ?? 1,
                attemptCount: g.count,
                bestScore: g.best,
                onTap: () => _open(g, attempts),
              ),
            if (showMissing)
              for (final m in missing)
                Builder(
                  builder: (context) {
                    final raw =
                        '${m['full_name'] ?? m['user_name'] ?? m['name'] ?? ''}';
                    final name = raw.trim().isEmpty
                        ? l10n.teacherStudentFallbackName
                        : raw;
                    return AppListRow(
                      key: Key(
                        'teacher_submission_missing_${m['student_id'] ?? m['id']}',
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      leading: TeacherClassAvatar(name),
                      title: name,
                      trailing: TeacherStatus(
                        l10n.teacherAssignmentNotSubmittedLabel,
                        tone: TeacherTone.warning,
                      ),
                    );
                  },
                ),
          ],
        ),
      ],
    );
  }
}
