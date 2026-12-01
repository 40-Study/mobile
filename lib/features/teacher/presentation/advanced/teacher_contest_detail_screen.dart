import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

import 'teacher_contest_status.dart';
import 'teacher_contest_editor.dart';

class TeacherContestScreen extends StatefulWidget {
  const TeacherContestScreen({super.key, required this.contestId, this.api});
  final String contestId;
  final TeacherApi? api;
  @override
  State<TeacherContestScreen> createState() => _TeacherContestScreenState();
}

class _TeacherContestScreenState extends State<TeacherContestScreen> {
  late final api = widget.api ?? TeacherApi();
  int revision = 0, page = 1;
  bool busy = false;
  Future<void> action(String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) {
        final l10n = AppLocalizations.of(c)!;
        return AlertDialog(
          title: Text(
            name == 'delete'
                ? l10n.teacherContestDeleteTitle
                : l10n.teacherContestSubmitTitle,
          ),
          content: Text(
            name == 'delete'
                ? l10n.teacherContestDeleteMessage
                : l10n.teacherContestSubmitMessage,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(l10n.goBack),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(l10n.confirm),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;
    setState(() => busy = true);
    try {
      if (name == 'delete') {
        await api.delete('/contests/${widget.contestId}');
        if (mounted) Navigator.pop(context);
      } else {
        await api.post('/contests/${widget.contestId}/submit-review');
        if (mounted) setState(() => revision++);
      }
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

  Future<void> editOnWeb() => showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(AppLocalizations.of(context)!.teacherEditOnWeb),
      content: Text(
        AppLocalizations.of(context)!.teacherEditOnWebCodingContest,
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(c),
          child: Text(AppLocalizations.of(context)!.teacherGotIt),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherContestDetailTitle),
        actions: [
          IconButton(
            tooltip: l10n.reload,
            onPressed: () => setState(() => revision++),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: TeacherAsyncView<dynamic>(
        key: ValueKey(revision),
        load: () => api.get('/contests/manage/${widget.contestId}'),
        builder: (context, raw) {
          final item = teacherMap(raw);
          final editable = ['DRAFT', 'REJECTED'].contains(item['status']);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                '${item['title']}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(contestStatus(item['status'], l10n)),
              const SizedBox(height: 16),
              Text('${item['description'] ?? ''}'),
              Text(
                l10n.teacherContestQuestionsDuration(
                  '${item['question_count'] ?? 0}',
                  '${item['duration_minutes'] ?? 0}',
                ),
              ),
              Text(
                l10n.teacherContestStart(
                  teacherDisplayDate(item['start_time']),
                ),
              ),
              Text(
                l10n.teacherContestEnd(teacherDisplayDate(item['end_time'])),
              ),
              if (item['reject_reason'] != null)
                Text(
                  l10n.teacherContestRejectReason('${item['reject_reason']}'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              if (editable) ...[
                FilledButton(
                  onPressed: busy ? null : () => action('review'),
                  child: Text(l10n.teacherContestSubmit),
                ),
                // Form mobile chưa gửi `problems`, sửa CODING luôn bị 400
                if (item['type'] == 'CODING')
                  OutlinedButton.icon(
                    onPressed: busy ? null : editOnWeb,
                    icon: const Icon(Icons.open_in_browser),
                    label: Text(l10n.teacherEditOnWeb),
                  )
                else
                  OutlinedButton(
                    onPressed: busy
                        ? null
                        : () async {
                            await teacherPush<void>(
                              context,
                              TeacherContestEditor(api: api, initial: item),
                            );
                            if (mounted) setState(() => revision++);
                          },
                    child: Text(l10n.teacherEdit),
                  ),
                TextButton(
                  onPressed: busy ? null : () => action('delete'),
                  child: Text(l10n.teacherContestDeleteDraft),
                ),
              ],
              TeacherSectionTitle(title: l10n.teacherContestParticipants),
              TeacherAsyncView<dynamic>(
                key: ValueKey('participants-$page-$revision'),
                load: () => api.get(
                  '/contests/manage/${widget.contestId}/participants',
                  query: {'page': page, 'limit': 20},
                ),
                builder: (context, raw) {
                  final people = teacherList(raw);
                  final total =
                      (teacherMap(raw)['total_count'] as num?)?.toInt() ??
                      people.length;
                  return Column(
                    children: [
                      if (people.isEmpty)
                        Text(l10n.teacherContestNoParticipants),
                      ...people.map(
                        (p) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('${p['user_name'] ?? ''}'),
                          subtitle: Text('${p['attempt_status'] ?? ''}'),
                          trailing: Text(
                            p['score'] == null
                                ? l10n.teacherContestNoScore
                                : l10n.teacherContestScore('${p['score']}'),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: page > 1
                                ? () => setState(() => page--)
                                : null,
                            child: Text(l10n.teacherPrevious),
                          ),
                          Text('$page'),
                          TextButton(
                            onPressed: page * 20 < total
                                ? () => setState(() => page++)
                                : null,
                            child: Text(l10n.teacherNext),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
