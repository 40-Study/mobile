import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/contests/teacher_contests_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_list_row.dart';

import 'teacher_contest_detail_screen.dart';
import 'teacher_contest_editor.dart';
import 'teacher_contest_status.dart';

export 'teacher_contest_detail_screen.dart' show TeacherContestScreen;
export 'teacher_contest_editor.dart' show TeacherContestEditor;
export 'teacher_contest_status.dart' show contestStatus;

class TeacherContestsScreen extends StatelessWidget {
  const TeacherContestsScreen({super.key, this.api});
  final TeacherApi? api;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherContestsCubit(
      contests: teacherRepo<TeacherContestRepository>(
        api,
        TeacherContestRepositoryImpl.new,
      ),
    )..load(),
    child: _TeacherContestsView(api: api),
  );
}

class _TeacherContestsView extends StatelessWidget {
  const _TeacherContestsView({required this.api});
  final TeacherApi? api;

  Future<void> _open(BuildContext context, Widget screen) async {
    final cubit = context.read<TeacherContestsCubit>();
    await teacherPush<void>(context, screen);
    await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<TeacherContestsCubit>();
    final state = context.watch<TeacherContestsCubit>().state;
    final page = state.page;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherAdvancedContestsTitle),
        actions: [
          IconButton(
            tooltip: l10n.reload,
            onPressed: cubit.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: AppSpacing.paddingScreenAll,
          child: FilledButton.icon(
            onPressed: () => _open(context, TeacherContestEditor(api: api)),
            icon: const Icon(Icons.add),
            label: Text(l10n.teacherContestsCreate),
          ),
        ),
      ),
      body: TeacherLoadView<TeacherContestPage>(
        state: state.load,
        onRetry: cubit.load,
        builder: (context, data) {
          final items = data.items;
          final total = data.total;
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
                      onTap: () => _open(
                        context,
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
                    onPressed: page > 1 ? () => cubit.goTo(page - 1) : null,
                    child: Text(l10n.teacherPrevious),
                  ),
                  Text(l10n.teacherPage('$page')),
                  TextButton(
                    onPressed: page * TeacherContestRepository.pageSize < total
                        ? () => cubit.goTo(page + 1)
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
