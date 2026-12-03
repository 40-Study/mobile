import 'package:flutter/material.dart';
import 'package:study/ui/components/app_list_row.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/theme/theme.dart';
import 'teacher_contest_result_screen.dart';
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
  int revision = 0;
  bool busy = false;
  Future<void> action(String name) async {
    if (busy) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await teacherConfirmSheet(
      context,
      title: name == 'delete'
          ? l10n.teacherContestDeleteTitle
          : l10n.teacherContestSubmitTitle,
      message: name == 'delete'
          ? l10n.teacherContestDeleteMessage
          : l10n.teacherContestSubmitMessage,
      confirmLabel: l10n.confirm,
      cancelLabel: l10n.goBack,
      danger: name == 'delete',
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

  Future<void> participants() async {
    var page = 1;
    final l10n = AppLocalizations.of(context)!;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: .8,
        child: StatefulBuilder(
          builder: (context, update) => SafeArea(
            child: TeacherAsyncView<dynamic>(
              refreshToken: page,
              load: () => api.get(
                '/contests/manage/${widget.contestId}/participants',
                query: {'page': page, 'limit': 20},
              ),
              builder: (context, raw) {
                final people = teacherList(raw);
                final total =
                    int.tryParse('${teacherMap(raw)['total_count']}') ??
                    people.length;
                return ListView(
                  children: [
                    Padding(
                      padding: AppSpacing.paddingScreenAll,
                      child: Text(
                        l10n.teacherContestParticipants,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    if (people.isEmpty)
                      Padding(
                        padding: AppSpacing.paddingScreenAll,
                        child: Text(l10n.teacherContestNoParticipants),
                      ),
                    ...teacherDivided(context, [
                      for (final p in people)
                        AppListRow(
                          title: '${p['user_name'] ?? ''}',
                          subtitle: p['score'] == null
                              ? l10n.teacherContestNoScore
                              : l10n.teacherContestScore('${p['score']}'),
                        ),
                    ]),
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        TextButton(
                          onPressed: page > 1
                              ? () => update(() => page--)
                              : null,
                          child: Text(l10n.teacherPrevious),
                        ),
                        TextButton(
                          onPressed: page * 20 < total
                              ? () => update(() => page++)
                              : null,
                          child: Text(l10n.teacherNext),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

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
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: AppSpacing.paddingScreenAll,
                  children: [
                    TeacherDetailHeader(
                      title: '${item['title']}',
                      status: TeacherStatus(
                        contestStatus(item['status'], l10n),
                        tone: item['status'] == 'PUBLISHED'
                            ? TeacherTone.success
                            : TeacherTone.neutral,
                      ),
                    ),
                    if ('${item['description'] ?? ''}'.isNotEmpty)
                      Text('${item['description']}'),
                    TeacherKeyValue(
                      l10n.teacherScheduleStart,
                      teacherDisplayDate(item['start_time']),
                    ),
                    TeacherKeyValue(
                      l10n.teacherScheduleEnd,
                      teacherDisplayDate(item['end_time']),
                    ),
                    TeacherKeyValue(
                      l10n.teacherContestDurationLabel,
                      l10n.teacherLessonMinutes(
                        '${item['duration_minutes'] ?? 0}',
                      ),
                    ),
                    TeacherKeyValue(
                      l10n.teacherQuizEditorTitle,
                      '${item['question_count'] ?? 0}',
                    ),
                    if (contestPhase(item['phase'], l10n).isNotEmpty)
                      TeacherStatus(contestPhase(item['phase'], l10n)),
                    if (item['reject_reason'] != null)
                      TeacherNote(
                        text: l10n.teacherContestRejectReason(
                          '${item['reject_reason']}',
                        ),
                        tone: TeacherTone.danger,
                      ),
                    if (editable) ...[
                      // CODING mobile chưa có payload problems; giữ lối sửa trên web.
                      if (item['type'] == 'CODING')
                        AppListRow(
                          title: l10n.teacherEditOnWeb,
                          onTap: busy ? null : editOnWeb,
                        )
                      else
                        AppListRow(
                          title: l10n.teacherEdit,
                          onTap: busy
                              ? null
                              : () async {
                                  await teacherPush<void>(
                                    context,
                                    TeacherContestEditor(
                                      api: api,
                                      initial: item,
                                    ),
                                  );
                                  if (mounted) setState(() => revision++);
                                },
                        ),
                      AppListRow(
                        title: l10n.teacherContestDeleteDraft,
                        onTap: busy ? null : () => action('delete'),
                      ),
                    ],
                    const Divider(height: 1),
                    AppListRow(
                      title: l10n.teacherContestParticipants,
                      subtitle: '${item['participant_count'] ?? 0}',
                      onTap: participants,
                    ),
                    AppListRow(
                      title: l10n.teacherCourseResults,
                      onTap: () => teacherPush<void>(
                        context,
                        TeacherContestResultScreen(
                          api: api,
                          contestId: widget.contestId,
                          title: '${item['title']}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (editable)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: AppSpacing.paddingScreenAll,
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: busy ? null : () => action('review'),
                        child: Text(l10n.teacherContestSubmit),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
