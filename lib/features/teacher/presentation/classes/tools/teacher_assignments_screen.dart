import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/bloc/assignments/teacher_assignments_cubit.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_detail.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_todo_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Bài tập mọi lớp (☰ › Bài tập). BE chưa có API gộp → tải song song từng lớp.
class TeacherAssignmentsScreen extends StatefulWidget {
  const TeacherAssignmentsScreen({
    super.key,
    this.api,
    this.organizationId,
    this.todoBadge = 0,
    this.onTodoCounts,
  });
  final TeacherApi? api;
  final String? organizationId;

  /// Số việc bài tập (badge_count) hiện trên nút "Việc bài tập".
  final int todoBadge;
  final ValueChanged<TeacherTodoCount>? onTodoCounts;
  @override
  State<TeacherAssignmentsScreen> createState() =>
      _TeacherAssignmentsScreenState();
}

class _TeacherAssignmentsScreenState extends State<TeacherAssignmentsScreen> {
  /// API cho màn con (màn con nhận `api` bắt buộc); null → DI/bản thật.
  late final TeacherApi _api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  late final TeacherAssignmentsCubit _cubit = TeacherAssignmentsCubit(
    assignments: teacherRepo<TeacherAssignmentRepository>(
      widget.api,
      TeacherAssignmentRepositoryImpl.new,
    ),
    organizationId: widget.organizationId,
    todoBadge: widget.todoBadge,
  )..load();
  String? _classId;
  int _state = 0;

  List<TeacherClassData> get _classes =>
      _cubit.state.load.data?.classes ?? const [];

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _todo() async {
    await teacherPush<void>(
      context,
      TeacherAssignmentTodoScreen(
        api: _api,
        organizationId: widget.organizationId,
        onCounts: (counts) {
          _cubit.todoCountsChanged(counts);
          widget.onTodoCounts?.call(counts);
        },
      ),
    );
    await _cubit.refresh();
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context)!;
    final writable = _classes.where((c) => c.canManage).toList();
    if (writable.isEmpty) return;
    // Chọn lớp trước rồi mở màn bài tập của lớp (form tạo có sẵn ở đó)
    final picked = writable.length == 1
        ? writable.first
        : await showModalBottomSheet<TeacherClassData>(
            context: context,
            showDragHandle: true,
            builder: (context) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text(
                      l10n.teacherAssignmentsPickClass,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  for (final c in writable)
                    ListTile(
                      title: Text(c.name),
                      onTap: () => Navigator.pop(context, c),
                    ),
                ],
              ),
            ),
          );
    if (picked == null || !mounted) return;
    await teacherPush<void>(
      context,
      Scaffold(
        appBar: AppBar(title: Text(picked.name)),
        body: TeacherAssignmentScreen(
          api: _api,
          classId: picked.id,
          canWrite: true,
          embedded: true,
        ),
      ),
    );
    await _cubit.refresh();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _cubit,
    child: BlocBuilder<TeacherAssignmentsCubit, TeacherAssignmentsState>(
      builder: _content,
    ),
  );

  Widget _content(BuildContext context, TeacherAssignmentsState state) {
    final l10n = AppLocalizations.of(context)!;
    final todoBadge = state.todoBadge;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherAssignmentsTitle),
        actions: [
          IconButton(
            key: const Key('teacher_assignments_todo'),
            tooltip: l10n.teacherTodoTitle,
            onPressed: _todo,
            icon: Badge(
              isLabelVisible: todoBadge > 0,
              label: Text('$todoBadge'),
              child: const Icon(Icons.task_alt_rounded),
            ),
          ),
          IconButton(
            key: const Key('teacher_assignments_create'),
            tooltip: l10n.teacherAssignmentCreate,
            onPressed: _create,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: TeacherLoadView<TeacherAssignmentsOverview>(
        state: state.load,
        onRetry: _cubit.load,
        builder: (context, overview) {
          final all = overview.rows;
          if (all.isEmpty) {
            return AppStateView(
              icon: Icons.assignment_outlined,
              title: l10n.teacherAssignmentEmpty,
            );
          }
          final classes = {for (final r in all) r.classData.id: r.classData};
          final ids = classes.keys.toList();
          final rows = all
              .where((r) => _classId == null || r.classData.id == _classId)
              .where((r) => r.state == _state)
              .toList();
          return RefreshIndicator(
            onRefresh: _cubit.refresh,
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                if (classes.length > 1)
                  TeacherFilterChips(
                    labels: [
                      l10n.teacherAbsenceAllClasses,
                      for (final c in classes.values) c.name,
                    ],
                    selected: _classId == null ? 0 : ids.indexOf(_classId!) + 1,
                    onSelected: (i) =>
                        setState(() => _classId = i == 0 ? null : ids[i - 1]),
                  ),
                TeacherFilterChips(
                  labels: [
                    l10n.teacherAssignmentsOpen,
                    l10n.teacherAssignmentDraft,
                    l10n.teacherAssignmentsClosed,
                  ],
                  selected: _state,
                  onSelected: (i) => setState(() => _state = i),
                ),
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxl),
                    child: AppStateView(
                      icon: Icons.assignment_outlined,
                      title: l10n.teacherAssignmentEmpty,
                    ),
                  )
                else
                  TeacherSection(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xs,
                      AppSpacing.lg,
                      0,
                    ),
                    children: [
                      for (final r in rows)
                        AppListRow(
                          key: Key('teacher_assignments_${r.id}'),
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          title: r.title,
                          subtitle: [
                            r.classData.name,
                            if (r.deadline != null)
                              l10n.teacherAssignmentsDue(
                                DateFormat('dd/MM').format(r.deadline!),
                              ),
                          ].join(' · '),
                          showChevron: true,
                          onTap: () async {
                            await teacherPush<void>(
                              context,
                              TeacherAssignmentDetail(
                                api: _api,
                                id: r.id,
                                canWrite: r.classData.canManage,
                              ),
                            );
                            await _cubit.refresh();
                          },
                        ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
