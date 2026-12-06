import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_detail.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_editor.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Trạng thái bài tập: nháp / đã công bố / đã đóng (quá hạn).
(String, TeacherTone) teacherAssignmentState(
  AppLocalizations l10n,
  Map<String, dynamic> a,
) {
  if (a['is_published'] != true) {
    return (l10n.teacherAssignmentDraft, TeacherTone.neutral);
  }
  final end = DateTime.tryParse('${a['end_time']}');
  if (end != null && end.isBefore(DateTime.now())) {
    return (l10n.teacherAssignmentsClosed, TeacherTone.neutral);
  }
  return (l10n.teacherAssignmentPublished, TeacherTone.success);
}

typedef _AssignmentsCubit = TeacherLoadCubit<List<Map<String, dynamic>>>;

/// Danh sách bài tập của một lớp (tab Bài tập hoặc màn riêng).
class TeacherAssignmentScreen extends StatelessWidget {
  const TeacherAssignmentScreen({
    super.key,
    required this.api,
    required this.classId,
    required this.canWrite,
    this.embedded = false,
  });
  final TeacherApi api;
  final String classId;
  final bool canWrite;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final repo = teacherRepo<TeacherAssignmentRepository>(
      api,
      TeacherAssignmentRepositoryImpl.new,
    );
    return BlocProvider(
      create: (_) =>
          _AssignmentsCubit(() => repo.classAssignments(classId))..load(),
      child: _AssignmentListView(screen: this),
    );
  }
}

class _AssignmentListView extends StatelessWidget {
  const _AssignmentListView({required this.screen});
  final TeacherAssignmentScreen screen;

  Future<void> create(BuildContext context) async {
    final cubit = context.read<_AssignmentsCubit>();
    final saved = await teacherPush<bool>(
      context,
      TeacherAssignmentEditor(api: screen.api, classId: screen.classId),
    );
    if (saved == true) await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<_AssignmentsCubit>();
    final body =
        BlocBuilder<
          _AssignmentsCubit,
          TeacherLoadState<List<Map<String, dynamic>>>
        >(
          builder: (context, state) =>
              TeacherLoadView<List<Map<String, dynamic>>>(
                state: state,
                onRetry: cubit.load,
                builder: (context, rows) => RefreshIndicator(
                  onRefresh: cubit.refresh,
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                    children: [
                      TeacherSection(
                        children: [
                          if (rows.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.md,
                              ),
                              child: Text(l10n.teacherAssignmentEmpty),
                            ),
                          for (final a in teacherSortAssignments(
                            rows,
                            DateTime.now(),
                          ))
                            _row(context, a),
                          if (screen.canWrite)
                            TeacherAddRow(
                              label: l10n.teacherAssignmentCreate,
                              onTap: () => create(context),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
        );
    if (screen.embedded) return body;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherAssignmentListTitle),
        actions: [
          if (screen.canWrite)
            IconButton(
              onPressed: () => create(context),
              tooltip: l10n.teacherAssignmentCreate,
              icon: const Icon(Icons.add),
            ),
        ],
      ),
      body: body,
    );
  }

  Widget _row(BuildContext context, Map<String, dynamic> a) {
    final l10n = AppLocalizations.of(context)!;
    final (label, tone) = teacherAssignmentState(l10n, a);
    final end = DateTime.tryParse('${a['end_time']}');
    return AppListRow(
      key: Key('teacher_assignment_${a['id']}'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      title: '${a['title']}',
      subtitle: end == null
          ? l10n.teacherAssignmentNoDeadline
          : l10n.teacherClassAssignmentDue(
              DateFormat('dd/MM').format(end.toLocal()),
            ),
      trailing: TeacherStatus(label, tone: tone),
      showChevron: true,
      onTap: () async {
        final cubit = context.read<_AssignmentsCubit>();
        await teacherPush<void>(
          context,
          TeacherAssignmentDetail(
            api: screen.api,
            id: '${a['id']}',
            canWrite: screen.canWrite,
          ),
        );
        await cubit.refresh();
      },
    );
  }
}
