import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_editor.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_class_tools_screen.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_overview.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_sessions_panel.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_students_panel.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Chi tiết lớp: 4 tab Tổng quan · Buổi · Học sinh · Bài tập (thay cho màn Công cụ lớp).
class TeacherClassScreen extends StatefulWidget {
  const TeacherClassScreen({
    super.key,
    required this.api,
    required this.classId,
    required this.workplaceLabel,
  });
  final TeacherApi api;
  final String classId;
  final String workplaceLabel;
  @override
  State<TeacherClassScreen> createState() => _TeacherClassScreenState();
}

class _TeacherClassScreenState extends State<TeacherClassScreen> {
  int _revision = 0;
  TeacherClassData? _detail;
  void _reload() => setState(() => _revision++);

  Future<TeacherClassData> _load() async {
    final detail = TeacherClassData(
      teacherPayload(await widget.api.get('/classes/${widget.classId}')),
    );
    // Quyền ghi bài tập cần đúng người dạy lớp, không chỉ can_manage
    detail.json['_assignment_write'] =
        detail.canManage &&
        await teacherAssignmentWriteAccess(widget.api, detail.json);
    if (mounted) setState(() => _detail = detail);
    return detail;
  }

  Future<void> _edit(TeacherClassData detail) async {
    await teacherPush<Object?>(
      context,
      TeacherClassEditor(api: widget.api, classData: detail),
    );
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final detail = _detail;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherClassTitle),
        actions: [
          if (detail != null && detail.canManage)
            IconButton(
              tooltip: l10n.teacherClassEditShort,
              onPressed: () => _edit(detail),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: TeacherAsyncView<TeacherClassData>(
        refreshToken: _revision,
        load: _load,
        builder: (context, detail) => DefaultTabController(
          length: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TeacherDetailHeader(
                overline: widget.workplaceLabel,
                title: detail.name,
                // Sĩ số đã có ở số liệu Tổng quan, đầu màn chỉ báo lưu trữ
                status: detail.archived
                    ? TeacherStatus(
                        teacherStatus('archived', l10n: l10n),
                        tone: TeacherTone.neutral,
                      )
                    : null,
              ),
              if (detail.archived)
                TeacherNote(
                  text: l10n.teacherClassArchivedReadOnly,
                  tone: TeacherTone.neutral,
                  icon: Icons.lock_outline_rounded,
                ),
              const SizedBox(height: AppSpacing.sm),
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Theme.of(context).colorScheme.outlineVariant,
                tabs: [
                  Tab(text: l10n.tabOverview),
                  Tab(
                    key: const Key('teacher_class_tab_sessions'),
                    text: l10n.teacherClassTabSessionsShort,
                  ),
                  Tab(text: l10n.teacherClassTabStudentsShort),
                  Tab(text: l10n.teacherClassTabAssignments),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    TeacherClassOverview(
                      api: widget.api,
                      detail: detail,
                      workplaceLabel: widget.workplaceLabel,
                    ),
                    TeacherClassSessionsPanel(
                      api: widget.api,
                      detail: detail,
                      workplaceLabel: widget.workplaceLabel,
                    ),
                    TeacherClassStudentsPanel(
                      api: widget.api,
                      detail: detail,
                      onChanged: _reload,
                    ),
                    TeacherAssignmentScreen(
                      api: widget.api,
                      classId: detail.id,
                      canWrite: detail.json['_assignment_write'] == true,
                      embedded: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
