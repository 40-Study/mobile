import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context)!;
    // Field keys là label đã dịch, dùng chung cho validate/save
    final type = l10n.teacherAssignmentFieldType;
    final title = l10n.teacherAssignmentFieldTitle;
    final content = l10n.teacherAssignmentFieldContent;
    final languages = l10n.teacherAssignmentFieldLanguages;
    final difficulty = l10n.teacherAssignmentFieldDifficulty;
    final code = l10n.teacherAssignmentFieldStarterCode;
    final startLabel = l10n.teacherAssignmentFieldStart;
    final deadline = l10n.teacherAssignmentFieldDeadline;
    final allowLate = l10n.teacherAssignmentFieldAllowLate;
    final latePenalty = l10n.teacherAssignmentFieldLatePenalty;
    final maxLateDays = l10n.teacherAssignmentFieldMaxLateDays;
    final grace = l10n.teacherAssignmentFieldGracePeriod;
    final saved = await teacherToolForm(
      context,
      title: l10n.teacherAssignmentNewTitle,
      choices: {
        difficulty: {
          'easy': l10n.teacherDifficultyEasy,
          'medium': l10n.teacherDifficultyMedium,
          'hard': l10n.teacherDifficultyHard,
        },
        type: {
          'homework': l10n.teacherAssignmentTypeHomework,
          'project': l10n.teacherAssignmentTypeProject,
        },
        allowLate: {
          'true': l10n.teacherAssignmentAllow,
          'false': l10n.teacherAssignmentDisallow,
        },
      },
      dateFields: {startLabel, deadline},
      multilineFields: {content, code},
      fields: {
        type: 'homework',
        title: '',
        content: '',
        languages: 'python',
        difficulty: 'easy',
        code: '',
        startLabel: '',
        deadline: '',
        allowLate: 'false',
        latePenalty: '0',
        maxLateDays: '0',
        grace: '0',
      },
      validate: (v) {
        if (v[title]!.length < 3 || v[content]!.isEmpty) {
          return l10n.teacherAssignmentCreateInvalidTitle;
        }
        if (!['easy', 'medium', 'hard'].contains(v[difficulty])) {
          return l10n.teacherAssignmentInvalidDifficulty;
        }
        if (v[languages]!.split(',').every((s) => s.trim().isEmpty)) {
          return l10n.teacherAssignmentLanguageRequired;
        }
        final start = v[startLabel]!, end = v[deadline]!;
        if ((start.isNotEmpty && DateTime.tryParse(start) == null) ||
            (end.isNotEmpty && DateTime.tryParse(end) == null)) {
          return l10n.teacherAssignmentInvalidTimes;
        }
        if (start.isNotEmpty &&
            end.isNotEmpty &&
            !DateTime.parse(end).isAfter(DateTime.parse(start))) {
          return l10n.teacherAssignmentDeadlineAfterStart;
        }
        if (!['true', 'false'].contains(v[allowLate])) {
          return l10n.teacherAssignmentAllowLateInvalid;
        }
        for (final key in [latePenalty, maxLateDays, grace]) {
          final n = int.tryParse(v[key]!);
          if (n == null || n < 0 || (key == latePenalty && n > 100)) {
            return l10n.teacherFieldInvalid(key);
          }
        }
        return null;
      },
      save: (v) async {
        await widget.api.post(
          '/assignments',
          data: {
            'class_id': widget.classId,
            'type': v[type],
            'title': v[title],
            'description': v[content],
            'difficulty': v[difficulty],
            'language': v[languages]!
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList(),
            'starter_code': v[code],
            'time_limit': 2,
            'memory_limit': 256,
            if (v[startLabel]!.isNotEmpty)
              'start_time': DateTime.parse(
                v[startLabel]!,
              ).toUtc().toIso8601String(),
            if (v[deadline]!.isNotEmpty)
              'end_time': DateTime.parse(
                v[deadline]!,
              ).toUtc().toIso8601String(),
            'allow_late_submission': v[allowLate] == 'true',
            'late_penalty_percent': int.parse(v[latePenalty]!),
            'max_late_days': int.parse(v[maxLateDays]!),
            'grace_period_minutes': int.parse(v[grace]!),
          },
        );
      },
    );
    if (saved && mounted) setState(() => revision++);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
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
                  label: Text(l10n.teacherAssignmentCreate),
                ),
              ),
            ),
          Expanded(
            child: TeacherAsyncView<List<Map<String, dynamic>>>(
              key: ValueKey(revision),
              load: () => toolPages(
                widget.api,
                '/classes/${widget.classId}/assignments',
              ),
              builder: (context, rows) => rows.isEmpty
                  ? Center(child: Text(l10n.teacherAssignmentEmpty))
                  : ListView.separated(
                      itemCount: rows.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, i) => ListTile(
                        title: Text('${rows[i]['title']}'),
                        subtitle: Text(
                          '${teacherAssignmentDeadline(l10n, rows[i]['end_time'])}\n${rows[i]['is_published'] == true ? l10n.teacherAssignmentPublished : l10n.teacherAssignmentDraft} · ${teacherAssignmentDifficulty(l10n, rows[i]['difficulty'])}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          await Navigator.of(context).push(
                            teacherRoute<void>(
                              context,
                              builder: (_) => TeacherAssignmentDetail(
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
}
