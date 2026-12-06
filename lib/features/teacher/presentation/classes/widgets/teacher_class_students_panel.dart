import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_members.dart';
import 'package:study/features/teacher/presentation/students/teacher_students_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_class_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Tab Học sinh: xem chi tiết và ghi danh; chỉ quản trị hệ thống được xoá.
class TeacherClassStudentsPanel extends StatefulWidget {
  const TeacherClassStudentsPanel({
    super.key,
    required this.api,
    required this.detail,
    required this.onChanged,
  });
  final TeacherApi api;
  final TeacherClassData detail;

  /// Sĩ số đổi → màn lớp tải lại đầu màn.
  final VoidCallback onChanged;
  @override
  State<TeacherClassStudentsPanel> createState() =>
      _TeacherClassStudentsPanelState();
}

class _TeacherClassStudentsPanelState extends State<TeacherClassStudentsPanel>
    with AutomaticKeepAliveClientMixin {
  late final _cubit = TeacherLoadCubit<List<Map<String, dynamic>>>(
    () => teacherRepo<TeacherClassRepository>(
      widget.api,
      TeacherClassRepositoryImpl.new,
    ).classStudents(widget.detail.id),
  )..load();
  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _changed() {
    _cubit.refresh();
    widget.onChanged();
  }

  String _name(Map<String, dynamic> s, AppLocalizations l10n) =>
      '${s['full_name'] ?? s['user_name'] ?? l10n.teacherStudentFallbackName}';

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final canManage = widget.detail.canManage;
    return BlocBuilder<
      TeacherLoadCubit<List<Map<String, dynamic>>>,
      TeacherLoadState<List<Map<String, dynamic>>>
    >(
      bloc: _cubit,
      builder: (context, state) => TeacherLoadView<List<Map<String, dynamic>>>(
        state: state,
        onRetry: _cubit.load,
        builder: (context, students) => RefreshIndicator(
          onRefresh: _cubit.refresh,
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.sm,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TeacherInlineStats(
                        items: [
                          ('${students.length}', l10n.teacherClassStatStudents),
                        ],
                      ),
                    ),
                    if (canManage)
                      TextButton.icon(
                        onPressed: () async {
                          if (await teacherAddMemberSheet(
                                context,
                                api: widget.api,
                                classId: widget.detail.id,
                                teachers: false,
                              ) &&
                              mounted) {
                            _changed();
                          }
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l10n.teacherClassAdd),
                      ),
                  ],
                ),
              ),
              if (students.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(l10n.teacherClassNoStudents),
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
                    for (final s in students)
                      AppListRow(
                        key: Key('teacher_class_student_${s['student_id']}'),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                        leading: TeacherClassAvatar(_name(s, l10n)),
                        title: _name(s, l10n),
                        subtitle: [
                          if ('${s['user_name'] ?? ''}'.isNotEmpty)
                            '${s['user_name']}',
                          if (s['enrolled_at'] != null)
                            l10n.teacherClassJoinedOn(
                              teacherClassShortDate(s['enrolled_at']),
                            ),
                        ].join(' · '),
                        onTap: () => teacherPush<Object?>(
                          context,
                          TeacherStudentDetailScreen(
                            api: widget.api,
                            student: TeacherStudent([
                              {
                                'id': s['student_id'],
                                'name': _name(s, l10n),
                                'student_id': s['user_name'],
                                'avatar': s['avatar_url'],
                                'class_name': widget.detail.name,
                                'status': s['status'],
                                'enrolled_at': s['enrolled_at'],
                              },
                            ]),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
