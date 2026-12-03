import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_detail.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_editor.dart';
import 'package:study/features/teacher/presentation/classes/tools/tool_form.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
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

/// Danh sách bài tập của một lớp (tab Bài tập hoặc màn riêng).
class TeacherAssignmentScreen extends StatefulWidget {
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
  State<TeacherAssignmentScreen> createState() =>
      _TeacherAssignmentScreenState();
}

class _TeacherAssignmentScreenState extends State<TeacherAssignmentScreen> {
  int revision = 0;

  Future<void> create() async {
    final saved = await teacherPush<bool>(
      context,
      TeacherAssignmentEditor(api: widget.api, classId: widget.classId),
    );
    if (saved == true && mounted) setState(() => revision++);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = TeacherAsyncView<List<Map<String, dynamic>>>(
      refreshToken: revision,
      load: () =>
          toolPages(widget.api, '/classes/${widget.classId}/assignments'),
      builder: (context, rows) => RefreshIndicator(
        onRefresh: () async => setState(() => revision++),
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
                for (final a in teacherSortAssignments(rows, DateTime.now()))
                  _row(context, a),
                if (widget.canWrite)
                  TeacherAddRow(
                    label: l10n.teacherAssignmentCreate,
                    onTap: create,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherAssignmentListTitle),
        actions: [
          if (widget.canWrite)
            IconButton(
              onPressed: create,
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
        await teacherPush<void>(
          context,
          TeacherAssignmentDetail(
            api: widget.api,
            id: '${a['id']}',
            canWrite: widget.canWrite,
          ),
        );
        if (mounted) setState(() => revision++);
      },
    );
  }
}
