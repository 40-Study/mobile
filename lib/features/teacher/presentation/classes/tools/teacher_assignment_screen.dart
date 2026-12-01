import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:study/theme/app_spacing.dart';
import '../../../data/teacher_api.dart';
import '../../widgets/teacher_widgets.dart';
import 'tool_form.dart';

import 'assignment_format.dart';
import 'teacher_assignment_detail.dart';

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
    final saved = await teacherToolForm(
      context,
      title: context.l10n.teacherAssignmentNewTitle,
      multilineFields: {
        context.l10n.teacherAssignmentFieldContent,
        context.l10n.teacherAssignmentFieldStarterCode,
      },
      choices: {
        context.l10n.teacherAssignmentFieldDifficulty: {
          'easy': context.l10n.teacherDifficultyEasy,
          'medium': context.l10n.teacherDifficultyMedium,
          'hard': context.l10n.teacherDifficultyHard,
        },
        context.l10n.teacherAssignmentFieldType: {
          'homework': context.l10n.teacherAssignmentTypeHomework,
          'project': context.l10n.teacherAssignmentTypeProject,
        },
        context.l10n.teacherAssignmentFieldAllowLate: {
          'true': context.l10n.teacherAssignmentAllow,
          'false': context.l10n.teacherAssignmentDisallow,
        },
      },
      dateFields: {
        context.l10n.teacherAssignmentFieldStart,
        context.l10n.teacherAssignmentFieldDeadline,
      },
      fields: {
        context.l10n.teacherAssignmentFieldType: 'homework',
        context.l10n.teacherAssignmentFieldTitle: '',
        context.l10n.teacherAssignmentFieldContent: '',
        context.l10n.teacherAssignmentFieldLanguages: 'python',
        context.l10n.teacherAssignmentFieldDifficulty: 'easy',
        context.l10n.teacherAssignmentFieldStarterCode: '',
        context.l10n.teacherAssignmentFieldStart: '',
        context.l10n.teacherAssignmentFieldDeadline: '',
        context.l10n.teacherAssignmentFieldAllowLate: 'false',
        context.l10n.teacherAssignmentFieldLatePenalty: '0',
        context.l10n.teacherAssignmentFieldMaxLateDays: '0',
        context.l10n.teacherAssignmentFieldGracePeriod: '0',
      },
      validate: (v) {
        if (v[context.l10n.teacherAssignmentFieldTitle]!.length < 3 ||
            v[context.l10n.teacherAssignmentFieldContent]!.isEmpty) {
          return context.l10n.teacherAssignmentCreateInvalidTitle;
        }
        if (![
          'easy',
          'medium',
          'hard',
        ].contains(v[context.l10n.teacherAssignmentFieldDifficulty])) {
          return context.l10n.teacherAssignmentInvalidDifficulty;
        }
        if (v[context.l10n.teacherAssignmentFieldLanguages]!
            .split(',')
            .every((s) => s.trim().isEmpty)) {
          return context.l10n.teacherAssignmentLanguageRequired;
        }
        final start = v[context.l10n.teacherAssignmentFieldStart]!,
            end = v[context.l10n.teacherAssignmentFieldDeadline]!;
        if ((start.isNotEmpty && DateTime.tryParse(start) == null) ||
            (end.isNotEmpty && DateTime.tryParse(end) == null)) {
          return context.l10n.teacherAssignmentInvalidTimes;
        }
        if (start.isNotEmpty &&
            end.isNotEmpty &&
            !DateTime.parse(end).isAfter(DateTime.parse(start))) {
          return context.l10n.teacherAssignmentDeadlineAfterStart;
        }
        if (![
          'true',
          'false',
        ].contains(v[context.l10n.teacherAssignmentFieldAllowLate])) {
          return context.l10n.teacherAssignmentAllowLateInvalid;
        }
        for (final key in [
          context.l10n.teacherAssignmentFieldLatePenalty,
          context.l10n.teacherAssignmentFieldMaxLateDays,
          context.l10n.teacherAssignmentFieldGracePeriod,
        ]) {
          final n = int.tryParse(v[key]!);
          if (n == null || n < 0 || (key.contains('%') && n > 100)) {
            return context.l10n.teacherFieldInvalid('$key');
          }
        }
        return null;
      },
      save: (v) async {
        await widget.api.post(
          '/assignments',
          data: {
            'class_id': widget.classId,
            'type': v[context.l10n.teacherAssignmentFieldType],
            'title': v[context.l10n.teacherAssignmentFieldTitle],
            'description': v[context.l10n.teacherAssignmentFieldContent],
            'difficulty': v[context.l10n.teacherAssignmentFieldDifficulty],
            'language': v[context.l10n.teacherAssignmentFieldLanguages]!
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList(),
            'starter_code': v[context.l10n.teacherAssignmentFieldStarterCode],
            'time_limit': 2,
            'memory_limit': 256,
            if (v[context.l10n.teacherAssignmentFieldStart]!.isNotEmpty)
              'start_time': DateTime.parse(
                v[context.l10n.teacherAssignmentFieldStart]!,
              ).toUtc().toIso8601String(),
            if (v[context.l10n.teacherAssignmentFieldDeadline]!.isNotEmpty)
              'end_time': DateTime.parse(
                v[context.l10n.teacherAssignmentFieldDeadline]!,
              ).toUtc().toIso8601String(),
            'allow_late_submission':
                v[context.l10n.teacherAssignmentFieldAllowLate] == 'true',
            'late_penalty_percent': int.parse(
              v[context.l10n.teacherAssignmentFieldLatePenalty]!,
            ),
            'max_late_days': int.parse(
              v[context.l10n.teacherAssignmentFieldMaxLateDays]!,
            ),
            'grace_period_minutes': int.parse(
              v[context.l10n.teacherAssignmentFieldGracePeriod]!,
            ),
          },
        );
      },
    );
    if (saved && mounted) setState(() => revision++);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: widget.embedded
        ? null
        : AppBar(
            title: Text(context.l10n.teacherAssignmentListTitle),
            actions: [
              if (widget.canWrite)
                IconButton(
                  onPressed: create,
                  tooltip: context.l10n.teacherAssignmentCreate,
                  icon: const Icon(Icons.add),
                ),
            ],
          ),
    body: Column(
      children: [
        if (widget.embedded && widget.canWrite)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: AppSpacing.sm,
              ),
              child: TextButton.icon(
                onPressed: create,
                icon: const Icon(Icons.add),
                label: Text(context.l10n.teacherAssignmentCreate),
              ),
            ),
          ),
        Expanded(
          child: TeacherAsyncView<List<Map<String, dynamic>>>(
            key: ValueKey(revision),
            load: () =>
                toolPages(widget.api, '/classes/${widget.classId}/assignments'),
            builder: (context, rows) => rows.isEmpty
                ? Center(child: Text(context.l10n.teacherAssignmentEmpty))
                : ListView.separated(
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) => ListTile(
                      title: Text('${rows[i]['title']}'),
                      subtitle: Text(
                        '${teacherAssignmentDeadline(context.l10n, rows[i]['end_time'])}\n${rows[i]['is_published'] == true ? 'Đã công bố' : 'Bản nháp'} · ${teacherAssignmentDifficulty(context.l10n, rows[i]['difficulty'])}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        final ids = rows.map((r) => '${r['id']}').toList();
                        await Navigator.of(context).push(
                          teacherRoute<void>(
                            context,
                            builder: (_) => ids.length > 1
                                ? TeacherAssignmentPager(
                                    api: widget.api,
                                    assignmentIds: ids,
                                    initialIndex: i,
                                    canWrite: widget.canWrite,
                                  )
                                : TeacherAssignmentDetail(
                                    api: widget.api,
                                    id: '${rows[i]['id']}',
                                    canWrite: widget.canWrite,
                                  ),
                          ),
                        );
                        if (mounted) setState(() => revision++);
                      },
                    ),
                  ),
          ),
        ),
      ],
    ),
  );
}
