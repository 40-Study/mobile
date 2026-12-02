import 'package:flutter/material.dart';
import 'package:study/ui/components/app_list_row.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/theme/theme.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

import 'teacher_contest_status.dart';
import 'teacher_contest_detail_screen.dart';
import 'teacher_contest_editor.dart';
export 'teacher_contest_status.dart' show contestStatus;
export 'teacher_contest_detail_screen.dart' show TeacherContestScreen;
export 'teacher_contest_editor.dart' show TeacherContestEditor;

class TeacherContestsScreen extends StatefulWidget {
  const TeacherContestsScreen({super.key, this.api});
  final TeacherApi? api;
  @override
  State<TeacherContestsScreen> createState() => _TeacherContestsScreenState();
}

class _TeacherContestsScreenState extends State<TeacherContestsScreen> {
  late final api = widget.api ?? TeacherApi();
  int revision = 0, page = 1;
  Future<void> open(Widget screen) async {
    await teacherPush<void>(context, screen);
    if (mounted) setState(() => revision++);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherAdvancedContestsTitle),
        actions: [
          IconButton(
            tooltip: l10n.reload,
            onPressed: () => setState(() => revision++),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: AppSpacing.paddingScreenAll,
          child: FilledButton.icon(
            onPressed: () => open(TeacherContestEditor(api: api)),
            icon: const Icon(Icons.add),
            label: Text(l10n.teacherContestsCreate),
          ),
        ),
      ),
      body: TeacherAsyncView<dynamic>(
        key: ValueKey(revision),
        load: () =>
            api.get('/contests/manage', query: {'page': page, 'limit': 20}),
        builder: (context, raw) {
          final data = teacherMap(raw), items = teacherList(raw);
          final total = (data['total_count'] as num?)?.toInt() ?? items.length;
          return ListView(
            padding: const EdgeInsets.only(bottom: 90),
            children: [
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.teacherContestsEmpty),
                ),
              ...items.map(
                (e) => Column(
                  children: [
                    AppListRow(
                      leading: SizedBox(
                        width: 52,
                        child: Text(
                          teacherDisplayDate(e['start_time']).split(' ').first,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                      title: '${e['title']}',
                      subtitle: [
                        l10n
                            .teacherContestsSubtitle(
                              '',
                              int.tryParse('${e['participant_count']}') ?? 0,
                            )
                            .replaceFirst(' · ', ''),
                        l10n.teacherResourceQuestionCount(
                          int.tryParse('${e['question_count']}') ?? 0,
                        ),
                        contestPhase(e['phase'], l10n),
                      ].where((part) => part.isNotEmpty).join(' · '),
                      trailing: SizedBox(
                        width: 104,
                        child: TeacherStatus(
                          contestStatus(e['status'], l10n),
                          tone: e['status'] == 'PUBLISHED'
                              ? TeacherTone.success
                              : TeacherTone.neutral,
                        ),
                      ),
                      onTap: () => open(
                        TeacherContestScreen(api: api, contestId: '${e['id']}'),
                      ),
                    ),
                    const Divider(height: 1),
                  ],
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  TextButton(
                    onPressed: page > 1
                        ? () => setState(() {
                            page--;
                            revision++;
                          })
                        : null,
                    child: Text(l10n.teacherPrevious),
                  ),
                  Text(l10n.teacherPage('$page')),
                  TextButton(
                    onPressed: page * 20 < total
                        ? () => setState(() {
                            page++;
                            revision++;
                          })
                        : null,
                    child: Text(l10n.teacherNext),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
