import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/contests/teacher_contest_detail_cubit.dart';
import 'package:study/features/teacher/bloc/contests/teacher_contests_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_list_row.dart';

import 'teacher_contest_editor.dart';
import 'teacher_contest_result_screen.dart';
import 'teacher_contest_status.dart';

class TeacherContestScreen extends StatelessWidget {
  const TeacherContestScreen({super.key, required this.contestId, this.api});
  final String contestId;
  final TeacherApi? api;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherContestDetailCubit(
      contests: teacherRepo<TeacherContestRepository>(
        api,
        TeacherContestRepositoryImpl.new,
      ),
      contestId: contestId,
    )..load(),
    child: _TeacherContestView(contestId: contestId, api: api),
  );
}

class _TeacherContestView extends StatefulWidget {
  const _TeacherContestView({required this.contestId, this.api});
  final String contestId;
  final TeacherApi? api;
  @override
  State<_TeacherContestView> createState() => _TeacherContestViewState();
}

class _TeacherContestViewState extends State<_TeacherContestView> {
  // Màn con (sửa, kết quả) nhận TeacherApi; lấy từ DI/tham số
  late final api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  TeacherContestDetailCubit get _cubit =>
      context.read<TeacherContestDetailCubit>();

  Future<void> action(String name) async {
    if (_cubit.state.busy) return;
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
    final result = name == 'delete'
        ? await _cubit.delete()
        : await _cubit.submitReview();
    if (!mounted || result == null) return;
    switch (result) {
      case Success():
        if (name == 'delete') Navigator.pop(context);
      case FailureResult(error: final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              teacherFailureMessage(
                failure,
                l10n: AppLocalizations.of(context),
              ),
            ),
          ),
        );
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
    final l10n = AppLocalizations.of(context)!;
    final repo = teacherRepo<TeacherContestRepository>(
      widget.api,
      TeacherContestRepositoryImpl.new,
    );
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: .8,
        child: BlocProvider(
          create: (_) => TeacherContestParticipantsCubit(
            contests: repo,
            contestId: widget.contestId,
          )..load(),
          child: SafeArea(
            child:
                BlocBuilder<
                  TeacherContestParticipantsCubit,
                  TeacherContestsState
                >(
                  builder: (context, state) {
                    final cubit = context
                        .read<TeacherContestParticipantsCubit>();
                    final page = state.page;
                    return TeacherLoadView<TeacherContestPage>(
                      state: state.load,
                      onRetry: cubit.load,
                      builder: (context, data) {
                        final people = data.items;
                        final total = data.total;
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
                                      : l10n.teacherContestScore(
                                          '${p['score']}',
                                        ),
                                ),
                            ]),
                            Wrap(
                              alignment: WrapAlignment.center,
                              children: [
                                TextButton(
                                  onPressed: page > 1
                                      ? () => cubit.goTo(page - 1)
                                      : null,
                                  child: Text(l10n.teacherPrevious),
                                ),
                                TextButton(
                                  onPressed:
                                      page * TeacherContestRepository.pageSize <
                                          total
                                      ? () => cubit.goTo(page + 1)
                                      : null,
                                  child: Text(l10n.teacherNext),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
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
    final state = context.watch<TeacherContestDetailCubit>().state;
    final busy = state.busy;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherContestDetailTitle),
        actions: [
          IconButton(
            tooltip: l10n.reload,
            onPressed: _cubit.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: TeacherLoadView<Map<String, dynamic>>(
        state: state.load,
        onRetry: _cubit.load,
        builder: (context, item) {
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
                                  if (mounted) await _cubit.refresh();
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
