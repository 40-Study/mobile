import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/gradebook/teacher_grade_entry_cubit.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/grade_rules.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class _EntryRow {
  _EntryRow(this.student, this.grade, String initial)
    : controller = TextEditingController(text: initial),
      initial = initial;
  final Map<String, dynamic> student;
  final Map<String, dynamic>? grade;
  final TextEditingController controller;
  final FocusNode focus = FocusNode();
  final String initial;
  String get id => '${student['student_id']}';

  /// Đã rời lớp: chỉ xem, BE trả STUDENT_NOT_IN_CLASS nếu ghi
  bool get left => !teacherGradebookActive(student);
  String get value => controller.text.trim().replaceAll(',', '.');
  bool get changed => controller.text.trim() != initial;
  void dispose() {
    controller.dispose();
    focus.dispose();
  }
}

/// Nhập điểm cả lớp cho một cột: mỗi học sinh một ô số, "Tiếp" sang em kế tiếp.
class TeacherGradeEntryScreen extends StatelessWidget {
  const TeacherGradeEntryScreen({
    super.key,
    this.api,
    required this.classId,
    required this.column,
    this.canWrite = true,
  });
  final TeacherApi? api;
  final String classId;
  final Map<String, dynamic> column;
  final bool canWrite;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherGradeEntryCubit(
      gradebook: teacherRepo<TeacherGradebookRepository>(
        api,
        TeacherGradebookRepositoryImpl.new,
      ),
      classId: classId,
      column: column,
    )..load(),
    child: _GradeEntryView(canWrite: canWrite),
  );
}

class _GradeEntryView extends StatefulWidget {
  const _GradeEntryView({required this.canWrite});
  final bool canWrite;
  @override
  State<_GradeEntryView> createState() => _GradeEntryViewState();
}

class _GradeEntryViewState extends State<_GradeEntryView> {
  TeacherGradeEntryCubit get _cubit => context.read<TeacherGradeEntryCubit>();
  List<_EntryRow> _rows = [];
  TeacherGradeEntryData? _rowsFor;

  Map<String, dynamic> get _column => _cubit.column;
  TeacherGradeEntryState get _state => _cubit.state;
  bool get _busy => _state.saving;
  bool get _uncertain => _state.uncertain;
  // Sổ đã chốt thì khoá nhập dù màn mở từ đâu
  bool get _locked => _state.locked;
  bool get _canWrite => widget.canWrite && !_locked;
  bool get _dirty => _rows.any((r) => !r.left && r.changed);

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  /// Dựng lại ô nhập khi có dữ liệu sổ mới (giữ nháp sau lần lưu dở).
  void _syncRows(TeacherGradeEntryData data) {
    if (identical(data, _rowsFor)) return;
    _rowsFor = data;
    final rows = [
      for (final s in data.students)
        () {
          final g = teacherGradeFor(s, data.column);
          final score = num.tryParse('${g?['score']}');
          final row = _EntryRow(s, g, score == null ? '' : teacherScore(score));
          // Giữ nháp chưa lưu sau khi reload do lưu dở
          final draft = data.drafts[row.id];
          if (draft != null &&
              draft != row.initial &&
              num.tryParse(draft.replaceAll(',', '.')) !=
                  num.tryParse(row.initial)) {
            row.controller.text = draft;
          }
          return row;
        }(),
    ];
    final old = _rows;
    _rows = rows;
    // Dispose controller cũ sau frame để TextField kịp gỡ listener
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final r in old) {
        r.dispose();
      }
    });
  }

  String? _errorOf(_EntryRow r) {
    if (r.left || r.value.isEmpty || !r.changed) return null;
    final l10n = AppLocalizations.of(context)!;
    final v = num.tryParse(r.value);
    final max = num.tryParse('${_column['max_score']}');
    // Vượt thang báo "Tối đa N" ngay trên dòng
    if (v != null && max != null && v > max) {
      return l10n.teacherGradeMax(teacherScore(max));
    }
    return teacherScoreError(r.value, _column['max_score'], l10n: l10n);
  }

  Future<void> _save() async {
    if (_busy || _uncertain || !_canWrite) return;
    final l10n = AppLocalizations.of(context)!;
    if (_rows.any((r) => _errorOf(r) != null)) return;
    final outcome = await _cubit.save(
      fresh: {
        for (final r in _rows)
          if (!r.left && r.grade == null && r.changed && r.value.isNotEmpty)
            r.id: r.value,
      },
      edited: {
        for (final r in _rows)
          if (!r.left && r.grade != null && r.changed && r.value.isNotEmpty)
            '${r.grade!['id']}': r.value,
      },
      drafts: {for (final r in _rows) r.id: r.controller.text.trim()},
    );
    if (outcome == TeacherGradeSaveOutcome.saved && mounted) {
      teacherClassSnack(context, l10n.teacherGradeSaved);
    }
  }

  Future<void> _leave() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final discard = await teacherConfirmSheet(
      context,
      title: l10n.teacherGradeLeaveTitle,
      message: l10n.teacherGradeDiscardDrafts,
      confirmLabel: l10n.teacherDiscardChanges,
      cancelLabel: l10n.teacherKeepEditing,
      danger: true,
    );
    if (!discard || !mounted) return;
    for (final r in _rows) {
      r.controller.text = r.initial;
    }
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  String? _errorText(TeacherGradeEntryState state, AppLocalizations l10n) {
    final failure = state.failure;
    return switch (state.issue) {
      TeacherGradeSaveIssue.partial => l10n.teacherGradePartialSave,
      TeacherGradeSaveIssue.uncertain => l10n.teacherGradeUncertainSave,
      null =>
        failure == null ? null : teacherFailureMessage(failure, l10n: l10n),
    };
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherGradeEntryCubit, TeacherGradeEntryState>(
        builder: (context, state) {
          final data = state.load.data;
          if (data != null) _syncRows(data);
          return _content(context, state);
        },
      );

  Widget _content(BuildContext context, TeacherGradeEntryState state) {
    final l10n = AppLocalizations.of(context)!;
    final errors = _rows.where((r) => _errorOf(r) != null).length;
    final max = num.tryParse('${_column['max_score']}') ?? 10;
    final error = _errorText(state, l10n);
    return PopScope(
      canPop: !_dirty && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(title: Text('${_column['name'] ?? ''}')),
        body: TeacherLoadView<TeacherGradeEntryData>(
          state: state.load,
          onRetry: _cubit.load,
          builder: (context, _) {
            // Đếm "đã nhập" chỉ trên học sinh đang học
            final active = _rows.where((r) => !r.left).toList();
            final filled = active
                .where((r) => r.controller.text.trim().isNotEmpty)
                .length;
            return ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    0,
                  ),
                  child: TeacherInlineStats(
                    items: [
                      (
                        '${_column['weight'] ?? 1}',
                        l10n.teacherGradeEntryWeight,
                      ),
                      (teacherScore(max), l10n.teacherGradeEntryScale),
                      (
                        '$filled/${active.length}',
                        l10n.teacherGradeEntryEntered,
                      ),
                    ],
                  ),
                ),
                if (_locked)
                  TeacherNote(
                    title: l10n.teacherGradeLockedTitle,
                    text: l10n.teacherGradeLockedHint,
                    tone: TeacherTone.neutral,
                    icon: Icons.lock_outline_rounded,
                  ),
                if (error != null)
                  TeacherNote(
                    text: error,
                    tone: TeacherTone.danger,
                    icon: Icons.error_outline_rounded,
                  ),
                // Không rõ đã lưu: chỉ tải lại sổ mới mở khoá lưu (giữ nháp)
                if (state.uncertain &&
                    state.issue == TeacherGradeSaveIssue.uncertain)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: TextButton.icon(
                        key: const Key('teacher_grade_entry_reload'),
                        onPressed: state.load.isLoading ? null : _cubit.refresh,
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(l10n.retry),
                      ),
                    ),
                  ),
                TeacherSection(
                  children: [
                    for (var i = 0; i < _rows.length; i++)
                      _row(context, i, max),
                  ],
                ),
              ],
            );
          },
        ),
        bottomNavigationBar: _canWrite
            ? SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: FilledButton(
                    key: const Key('teacher_grade_entry_save'),
                    onPressed: _busy || _uncertain || errors > 0 || !_dirty
                        ? null
                        : _save,
                    child: Text(
                      _busy
                          ? l10n.teacherSaving
                          : errors > 0
                          ? l10n.teacherGradeSaveErrors(errors)
                          : l10n.teacherGradeSave,
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _row(BuildContext context, int i, num max) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final r = _rows[i];
    final error = _errorOf(r);
    final last = i == _rows.length - 1;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${r.student['student_name'] ?? ''}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (r.left)
                    Text(
                      l10n.teacherGradeLeftClass,
                      key: Key('teacher_grade_left_${r.id}'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    )
                  else if (error != null)
                    Text(
                      error,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: cs.error),
                    )
                  else if (r.controller.text.trim().isEmpty)
                    Text(
                      l10n.teacherGradeNotEntered,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            SizedBox(
              width: 104,
              child: _locked
                  ? GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(content: Text(l10n.teacherGradeLockedError)),
                        ),
                      child: _input(context, r, i, last, max, error),
                    )
                  : _input(context, r, i, last, max, error),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(
    BuildContext context,
    _EntryRow r,
    int i,
    bool last,
    num max,
    String? error,
  ) => TextField(
    key: Key('teacher_grade_input_${r.id}'),
    controller: r.controller,
    focusNode: r.focus,
    enabled: _canWrite && !_busy && !_uncertain && !r.left,
    textAlign: TextAlign.end,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
    // Phím "Tiếp" sang học sinh kế tiếp
    textInputAction: last ? TextInputAction.done : TextInputAction.next,
    onSubmitted: (_) {
      if (!last) _rows[i + 1].focus.requestFocus();
    },
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(
      isDense: true,
      suffixText: '/${teacherScore(max)}',
      errorText: error == null ? null : '',
      errorStyle: const TextStyle(height: 0, fontSize: 0),
    ),
  );
}
