import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/bloc/gradebook/teacher_gradebook_cubit.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_grade_columns_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_grade_entry_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/widgets/final_grades.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/students/teacher_students_screen.dart';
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
class TeacherGradebookScreen extends StatelessWidget {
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
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherGradebookCubit(
      gradebook: teacherRepo<TeacherGradebookRepository>(
        api,
        TeacherGradebookRepositoryImpl.new,
      ),
      classId: classId,
    )..load(),
    child: _TeacherGradebookView(screen: this),
  );
}

class _TeacherGradebookView extends StatelessWidget {
  const _TeacherGradebookView({required this.screen});
  final TeacherGradebookScreen screen;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherGradebookCubit, TeacherGradebookState>(
        builder: (context, state) => _GradebookBody(
          screen: screen,
          cubit: context.read<TeacherGradebookCubit>(),
          state: state,
        ),
      );
}

class _GradebookBody extends StatelessWidget {
  const _GradebookBody({
    required this.screen,
    required this.cubit,
    required this.state,
  });
  final TeacherGradebookScreen screen;
  final TeacherGradebookCubit cubit;
  final TeacherGradebookState state;

  TeacherApi get _api => screen.api;
  String get _classId => screen.classId;
  TeacherGradebook? get _book => state.data;
  bool get busy => state.busy;
  bool get _locked => cubit.locked;

  // Sổ đã chốt: mọi màn con chỉ đọc
  bool get _canWrite => screen.canWrite && !_locked;

  // Cột ảo (điểm chưa gắn cột) không được BE tính khi chốt
  bool get _hasRealColumns => _book?.hasRealColumns ?? false;

  Future<void> columnForm(
    BuildContext context, [
    Map<String, dynamic>? column,
  ]) async {
    if (await teacherGradeColumnForm(context, _api, _classId, column)) {
      await cubit.refresh();
    }
  }

  Future<void> _push(BuildContext context, Widget screen) async {
    await teacherPush<void>(context, screen);
    await cubit.refresh();
  }

  // Chốt = calculate rồi finalize; sau đó BE khoá sửa (GRADES_FINALIZED)
  Future<void> _finalize(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final book = _book;
    if (book == null || !_hasRealColumns) return;
    final incomplete = book.incompleteColumns;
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
    if (!ok || !context.mounted) return;
    final result = await cubit.finalize();
    if (result == null || !context.mounted) return;
    teacherClassSnack(
      context,
      result.when(
        success: (_) => l10n.teacherGradeFinalizedDone,
        failure: (f) => teacherFailureMessage(f, l10n: l10n),
      ),
    );
  }

  void _menu(BuildContext context, String action) => switch (action) {
    'columns' => _push(
      context,
      TeacherGradeColumnsScreen(
        api: _api,
        classId: _classId,
        canWrite: _canWrite,
      ),
    ),
    'add' => columnForm(context),
    'final' => _push(
      context,
      TeacherFinalGrades(api: _api, classId: _classId, canWrite: _canWrite),
    ),
    _ => _finalize(context),
  };

  void _openColumn(BuildContext context, Map<String, dynamic> column) {
    if (_locked) {
      teacherClassSnack(
        context,
        AppLocalizations.of(context)!.teacherGradeLockedError,
      );
    }
    _push(
      context,
      TeacherGradeEntryScreen(
        api: _api,
        classId: _classId,
        column: column,
        canWrite: _canWrite,
      ),
    );
  }

  void _openStudent(
    BuildContext context,
    Map<String, dynamic> s,
    double? average,
  ) => teacherPush<void>(
    context,
    TeacherStudentDetailScreen(
      api: _api,
      student: TeacherStudent([
        {
          'id': s['student_id'],
          'name': s['student_name'],
          'class_name': screen.className,
          'grade_average': average,
        },
      ]),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = TeacherLoadView<TeacherGradebook>(
      state: state.load,
      onRetry: cubit.load,
      builder: (context, book) {
        if (book.columns.isEmpty) {
          return AppStateView(
            icon: Icons.view_column_outlined,
            title: l10n.teacherGradeNoColumns,
            actionLabel: _canWrite ? l10n.teacherGradeAddColumn : null,
            onAction: _canWrite ? () => columnForm(context) : null,
          );
        }
        final avg = teacherClassAverage(book.students, book.columns);
        final incomplete = book.incompleteColumns;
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
              if (screen.className.isNotEmpty)
                Text(
                  screen.className,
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
                  _GradeTable(
                    book: book,
                    onColumn: (c) => _openColumn(context, c),
                  ),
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
    if (screen.embedded) return body;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherGradebookShort),
        actions: [
          PopupMenuButton<String>(
            key: const Key('teacher_gradebook_more'),
            tooltip: l10n.teacherGradeMore,
            enabled: !busy,
            icon: const Icon(Icons.more_horiz_rounded),
            onSelected: (action) => _menu(context, action),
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

  Widget _byColumn(BuildContext context, TeacherGradebook book) {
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
                    onTap: () => _openColumn(context, c),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _byStudent(BuildContext context, TeacherGradebook book) {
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
                    onTap: () => _openStudent(context, s, avg),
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
  final TeacherGradebook book;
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
