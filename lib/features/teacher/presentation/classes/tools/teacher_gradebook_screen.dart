import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_grade_columns_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_grade_entry_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';
import 'package:study/features/teacher/presentation/classes/tools/widgets/final_grades.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/students/teacher_students_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class _Book {
  _Book(this.columns, this.students, this.finalizedAt, {this.locked = false});
  final List<Map<String, dynamic>> columns;
  final List<Map<String, dynamic>> students;
  final DateTime? finalizedAt;

  /// BE is_finalized: khoá sửa điểm + cột.
  final bool locked;
}

/// Nhãn loại cột theo grade_type của BE.
String teacherGradeTypeLabel(AppLocalizations l10n, dynamic type) =>
    switch (type) {
      'assignment' => l10n.teacherGradeTypeAssignment,
      'quiz' => l10n.teacherGradeTypeQuiz,
      'midterm' => l10n.teacherGradeTypeMidterm,
      'final' => l10n.teacherGradeTypeFinal,
      'attendance' => l10n.teacherGradeTypeAttendance,
      'participation' => l10n.teacherGradeTypeParticipation,
      'project' => l10n.teacherGradeTypeProject,
      _ => l10n.teacherGradeTypeOther,
    };

/// Sổ điểm: điện thoại = tab Theo cột / Theo học sinh; màn rộng = bảng.
class TeacherGradebookScreen extends StatefulWidget {
  const TeacherGradebookScreen({
    super.key,
    required this.api,
    required this.classId,
    required this.canWrite,
    this.embedded = false,
    this.className = '',
  });
  final TeacherApi api;
  final String classId;
  final bool canWrite;
  final bool embedded;
  final String className;
  @override
  State<TeacherGradebookScreen> createState() => _TeacherGradebookScreenState();
}

class _TeacherGradebookScreenState extends State<TeacherGradebookScreen> {
  int revision = 0;
  bool busy = false;
  _Book? _book;
  String get path => '/classes/${widget.classId}';

  Future<_Book> load() async {
    // Ghép sĩ số lớp để học sinh chưa có điểm vẫn hiện
    final book = await teacherLoadGradebook(widget.api, widget.classId);
    // Final grades chỉ để hiện "Đã chốt"; lỗi thì bỏ qua
    DateTime? finalized;
    try {
      for (final r in await toolPages(widget.api, '$path/final-grades')) {
        final at = DateTime.tryParse('${r['finalized_at']}');
        if (at != null && (finalized == null || at.isAfter(finalized))) {
          finalized = at;
        }
      }
    } catch (_) {}
    final result = _Book(
      book.columns,
      book.students,
      finalized?.toLocal(),
      locked: book.finalized,
    );
    if (mounted) setState(() => _book = result);
    return result;
  }

  void _reload() => setState(() => revision++);

  bool get _locked => _book?.locked ?? false;

  // Sổ đã chốt: mọi màn con chỉ đọc
  bool get _canWrite => widget.canWrite && !_locked;

  // Cột ảo (điểm chưa gắn cột) không được BE tính khi chốt
  bool get _hasRealColumns =>
      _book?.columns.any((c) => c['orphan'] != true) ?? false;

  Future<void> columnForm([Map<String, dynamic>? column]) async {
    if (await teacherGradeColumnForm(
          context,
          widget.api,
          widget.classId,
          column,
        ) &&
        mounted) {
      _reload();
    }
  }

  Future<void> _push(Widget screen) async {
    await teacherPush<void>(context, screen);
    if (mounted) _reload();
  }

  // Chốt = calculate rồi finalize; sau đó BE khoá sửa (GRADES_FINALIZED)
  Future<void> _finalize() async {
    final l10n = AppLocalizations.of(context)!;
    final book = _book;
    if (book == null || !_hasRealColumns) return;
    final incomplete = teacherIncompleteColumns(book.students, book.columns);
    final ok = await teacherConfirmSheet(
      context,
      title: l10n.teacherGradeFinalizeTitle,
      message: l10n.teacherGradeFinalizeMessage,
      confirmLabel: l10n.teacherGradeFinalizeConfirm,
      cancelLabel: l10n.cancel,
      extra: incomplete > 0
          ? TeacherNote(
              text: l10n.teacherGradeFinalizeIncomplete(incomplete),
              tone: TeacherTone.warning,
              icon: Icons.warning_amber_rounded,
            )
          : null,
    );
    if (!ok || !mounted || busy) return;
    setState(() => busy = true);
    try {
      await widget.api.post('$path/final-grades/calculate');
      await widget.api.post('$path/final-grades/finalize');
      if (mounted) {
        teacherClassSnack(context, l10n.teacherGradeFinalizedDone);
        _reload();
      }
    } catch (e) {
      if (mounted)
        teacherClassSnack(context, teacherErrorMessage(e, l10n: l10n));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _menu(String action) => switch (action) {
    'columns' => _push(
      TeacherGradeColumnsScreen(
        api: widget.api,
        classId: widget.classId,
        canWrite: _canWrite,
      ),
    ),
    'add' => columnForm(),
    'final' => _push(
      TeacherFinalGrades(
        api: widget.api,
        classId: widget.classId,
        canWrite: _canWrite,
      ),
    ),
    _ => _finalize(),
  };

  void _openColumn(Map<String, dynamic> column) {
    if (_locked) {
      teacherClassSnack(
        context,
        AppLocalizations.of(context)!.teacherGradeLockedError,
      );
    }
    _push(
      TeacherGradeEntryScreen(
        api: widget.api,
        classId: widget.classId,
        column: column,
        canWrite: _canWrite,
      ),
    );
  }

  void _openStudent(Map<String, dynamic> s, double? average) =>
      teacherPush<void>(
        context,
        TeacherStudentDetailScreen(
          api: widget.api,
          student: TeacherStudent([
            {
              'id': s['student_id'],
              'name': s['student_name'],
              'class_name': widget.className,
              'grade_average': average,
            },
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = TeacherAsyncView<_Book>(
      refreshToken: revision,
      load: load,
      builder: (context, book) {
        if (book.columns.isEmpty) {
          return AppStateView(
            icon: Icons.view_column_outlined,
            title: l10n.teacherGradeNoColumns,
            actionLabel: _canWrite ? l10n.teacherGradeAddColumn : null,
            onAction: _canWrite ? columnForm : null,
          );
        }
        final avg = teacherClassAverage(book.students, book.columns);
        final incomplete = teacherIncompleteColumns(
          book.students,
          book.columns,
        );
        final graded = teacherGradedStudents(book.students, book.columns);
        final header = Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.className.isNotEmpty)
                Text(
                  widget.className,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              TeacherInlineStats(
                items: [
                  (
                    avg == null ? '–' : teacherScore(avg),
                    l10n.teacherGradeClassAvg,
                  ),
                  (
                    // Mẫu số chỉ tính học sinh đang học
                    '$graded/${teacherActiveGradebookStudents(book.students).length}',
                    l10n.teacherGradeGradedStudents,
                  ),
                  if (book.finalizedAt != null)
                    (
                      l10n.teacherGradeFinalized,
                      DateFormat('dd/MM').format(book.finalizedAt!),
                    )
                  else
                    ('$incomplete', l10n.teacherGradeIncomplete),
                ],
              ),
            ],
          ),
        );
        final layout = LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 720) {
              return ListView(
                children: [
                  header,
                  _GradeTable(book: book, onColumn: _openColumn),
                ],
              );
            }
            return DefaultTabController(
              length: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  TabBar(
                    dividerColor: Theme.of(context).colorScheme.outlineVariant,
                    tabs: [
                      Tab(text: l10n.teacherGradeByColumn),
                      Tab(text: l10n.teacherGradeByStudent),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _byColumn(context, book),
                        _byStudent(context, book),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
        if (!book.locked) return layout;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TeacherNote(
              key: const Key('teacher_gradebook_locked'),
              title: l10n.teacherGradeLockedTitle,
              text: book.finalizedAt == null
                  ? l10n.teacherGradeLockedHint
                  : l10n.teacherGradeLockedAt(
                      DateFormat('HH:mm dd/MM').format(book.finalizedAt!),
                    ),
              tone: TeacherTone.neutral,
              icon: Icons.lock_outline_rounded,
            ),
            Expanded(child: layout),
          ],
        );
      },
    );
    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherGradebookShort),
        actions: [
          PopupMenuButton<String>(
            key: const Key('teacher_gradebook_more'),
            tooltip: l10n.teacherGradeMore,
            enabled: !busy,
            icon: const Icon(Icons.more_horiz_rounded),
            onSelected: _menu,
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'columns',
                child: Text(l10n.teacherGradeManageColumns),
              ),
              if (_canWrite)
                PopupMenuItem(
                  value: 'add',
                  child: Text(l10n.teacherGradeColumnAdd),
                ),
              PopupMenuItem(
                value: 'final',
                child: Text(l10n.teacherFinalTitle),
              ),
              if (_canWrite)
                // 0 cột thật → BE không tính được, disable kèm lý do
                PopupMenuItem(
                  value: 'finalize',
                  enabled: _hasRealColumns,
                  child: _hasRealColumns
                      ? Text(l10n.teacherGradeFinalizeAction)
                      : ListTile(
                          contentPadding: EdgeInsets.zero,
                          enabled: false,
                          title: Text(l10n.teacherGradeFinalizeAction),
                          subtitle: Text(l10n.teacherGradeFinalizeNeedColumns),
                        ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (busy) const LinearProgressIndicator(),
          Expanded(child: body),
        ],
      ),
    );
  }

  Widget _byColumn(BuildContext context, _Book book) {
    final l10n = AppLocalizations.of(context)!;
    final total = teacherActiveGradebookStudents(book.students).length;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        TeacherSection(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          children: [
            for (final c in book.columns)
              Builder(
                builder: (context) {
                  final filled = teacherColumnFilled(book.students, c);
                  return AppListRow(
                    key: Key('teacher_grade_column_${c['id']}'),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    title: '${c['name']}',
                    subtitle: l10n.teacherGradeColumnSub(
                      teacherGradeTypeLabel(l10n, c['grade_type']),
                      '${c['weight']}',
                    ),
                    trailing: filled == 0 && total > 0
                        ? TeacherStatus(
                            l10n.teacherGradeNotEntered,
                            tone: TeacherTone.warning,
                          )
                        : Text(
                            '$filled/$total',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                    showChevron: true,
                    onTap: () => _openColumn(c),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _byStudent(BuildContext context, _Book book) {
    final l10n = AppLocalizations.of(context)!;
    if (book.students.isEmpty) {
      return AppStateView(
        icon: Icons.people_outline,
        title: l10n.teacherGradebookEmpty,
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        TeacherSection(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          children: [
            for (final s in book.students)
              Builder(
                builder: (context) {
                  final avg = teacherStudentAverage(s, book.columns);
                  final name = '${s['student_name'] ?? ''}';
                  final left = !teacherGradebookActive(s);
                  return AppListRow(
                    key: Key('teacher_grade_student_${s['student_id']}'),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    leading: TeacherClassAvatar(name),
                    title: name,
                    // Đã rời lớp: chỉ xem điểm cũ, BE chặn ghi
                    subtitle: [
                      if (left) l10n.teacherGradeLeftClass,
                      for (final c in book.columns)
                        _cell(teacherGradeFor(s, c)),
                    ].join(' · '),
                    trailing: TeacherToneText(
                      avg == null ? '–' : teacherScore(avg),
                      tone: teacherScoreTone(avg),
                    ),
                    onTap: () => _openStudent(s, avg),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }
}

String _cell(Map<String, dynamic>? grade) {
  final v = num.tryParse('${grade?['score']}');
  return v == null ? '–' : teacherScore(v);
}

/// Bảng học sinh × cột cho màn rộng; cột tên cố định, cuộn ngang phần điểm.
class _GradeTable extends StatelessWidget {
  const _GradeTable({required this.book, required this.onColumn});
  final _Book book;
  final ValueChanged<Map<String, dynamic>> onColumn;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    const rowH = 48.0, headH = 56.0;
    Widget cell(String text, {bool bold = false, double width = 96}) =>
        SizedBox(
          width: width,
          height: rowH,
          child: Center(
            child: Text(
              text,
              style: tt.bodyMedium?.copyWith(
                fontWeight: bold ? FontWeight.w900 : null,
              ),
            ),
          ),
        );
    final divider = Divider(height: 1, color: cs.outlineVariant);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.teacherGradeTableHint,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 200,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: headH,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.teacherGradeStudentCol,
                          style: tt.labelLarge,
                        ),
                      ),
                    ),
                    for (final s in book.students) ...[
                      divider,
                      SizedBox(
                        height: rowH,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            teacherGradebookActive(s)
                                ? '${s['student_name'] ?? ''}'
                                : '${s['student_name'] ?? ''} · '
                                      '${l10n.teacherGradeLeftClass}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.titleSmall,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          for (final c in book.columns)
                            InkWell(
                              onTap: () => onColumn(c),
                              child: SizedBox(
                                width: 96,
                                height: headH,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${c['name']}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: tt.labelLarge,
                                    ),
                                    Text(
                                      l10n.teacherGradeWeightShort(
                                        '${c['weight']}',
                                      ),
                                      style: tt.labelSmall?.copyWith(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          SizedBox(
                            width: 72,
                            height: headH,
                            child: Center(
                              child: Text(
                                l10n.teacherGradeAvg,
                                style: tt.labelLarge,
                              ),
                            ),
                          ),
                        ],
                      ),
                      for (final s in book.students) ...[
                        SizedBox(
                          width: book.columns.length * 96 + 72,
                          child: divider,
                        ),
                        Row(
                          children: [
                            for (final c in book.columns)
                              cell(_cell(teacherGradeFor(s, c))),
                            cell(
                              () {
                                final avg = teacherStudentAverage(
                                  s,
                                  book.columns,
                                );
                                return avg == null ? '–' : teacherScore(avg);
                              }(),
                              bold: true,
                              width: 72,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
