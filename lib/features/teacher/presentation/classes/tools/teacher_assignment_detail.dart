import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import '../../../data/teacher_api.dart';
import '../../widgets/teacher_widgets.dart';
import 'tool_form.dart';

import 'assignment_format.dart';
import 'teacher_assignment_records.dart';

class TeacherAssignmentDetail extends StatefulWidget {
  const TeacherAssignmentDetail({
    required this.api,
    required this.id,
    required this.canWrite,
  });
  final TeacherApi api;
  final String id;
  final bool canWrite;
  @override
  State<TeacherAssignmentDetail> createState() =>
      _TeacherAssignmentDetailState();
}

class _TeacherAssignmentDetailState extends State<TeacherAssignmentDetail> {
  int revision = 0;
  bool busy = false;
  Future<void> mutate(String action) async {
    final l10n = AppLocalizations.of(context)!;
    if (!await teacherToolConfirm(
      context,
      action == 'publish'
          ? l10n.teacherAssignmentPublishConfirm
          : l10n.teacherAssignmentUnpublishConfirm,
    )) {
      return;
    }
    if (!mounted || busy) return;
    setState(() => busy = true);
    try {
      await widget.api.post('/assignments/${widget.id}/$action');
      if (mounted) setState(() => revision++);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              teacherErrorMessage(e, l10n: AppLocalizations.of(context)),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final titleLabel = l10n.teacherAssignmentFieldTitle;
    final contentLabel = l10n.teacherAssignmentFieldContent;
    final codeLabel = l10n.teacherAssignmentFieldStarterCode;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherAssignmentDetailTitle)),
      body: TeacherAsyncView<Map<String, dynamic>>(
        key: ValueKey(revision),
        load: () async =>
            toolPayload(await widget.api.get('/assignments/${widget.id}')),
        builder: (context, a) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              '${a['title']}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              a['is_published'] == true
                  ? l10n.teacherAssignmentPublished
                  : l10n.teacherAssignmentDraft,
            ),
            const SizedBox(height: 16),
            SelectableText('${a['description']}'),
            const SizedBox(height: 16),
            Text(
              '${l10n.teacherAssignmentLanguages((a['language'] as List? ?? []).join(', '))}\n${teacherAssignmentDeadline(l10n, a['end_time'])}',
            ),
            if (widget.canWrite)
              Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    onPressed: busy
                        ? null
                        : () => mutate(
                            a['is_published'] == true ? 'unpublish' : 'publish',
                          ),
                    child: Text(
                      a['is_published'] == true
                          ? l10n.teacherAssignmentUnpublish
                          : l10n.teacherAssignmentPublish,
                    ),
                  ),
                  OutlinedButton(
                    onPressed: busy
                        ? null
                        : () async {
                            final saved = await teacherToolForm(
                              context,
                              title: l10n.teacherAssignmentEditTitle,
                              fields: {
                                titleLabel: '${a['title']}',
                                contentLabel: '${a['description']}',
                                codeLabel: '${a['starter_code'] ?? ''}',
                              },
                              multilineFields: {contentLabel, codeLabel},
                              validate: (v) =>
                                  v[titleLabel]!.length < 3 ||
                                      v[contentLabel]!.isEmpty
                                  ? l10n.teacherAssignmentEditInvalid
                                  : null,
                              save: (v) async {
                                await widget.api.put(
                                  '/assignments/${widget.id}',
                                  data: {
                                    'title': v[titleLabel],
                                    'description': v[contentLabel],
                                    'starter_code': v[codeLabel],
                                  },
                                );
                              },
                            );
                            if (saved && mounted) setState(() => revision++);
                          },
                    child: Text(l10n.teacherAssignmentEdit),
                  ),
                ],
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.teacherAssignmentTestcases),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => teacherPush<void>(
                context,
                TeacherAssignmentRecords(
                  api: widget.api,
                  id: widget.id,
                  tests: true,
                  canWrite: widget.canWrite,
                ),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.teacherAssignmentSubmissions),
              subtitle: Text(l10n.teacherAssignmentSubmissionsHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => teacherPush<void>(
                context,
                TeacherAssignmentRecords(
                  api: widget.api,
                  id: widget.id,
                  tests: false,
                  canWrite: false,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
