import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/courses/teacher_exercise_editor_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_list_row.dart';
import 'package:study/widgets/code_web_recommendation.dart';

import 'course_form_widgets.dart';
import 'editors/exercise_settings.dart';
import 'editors/testcase_editor.dart';
import 'exercise_submissions.dart';

class TeacherExerciseEditorScreen extends StatelessWidget {
  const TeacherExerciseEditorScreen({
    super.key,
    required this.api,
    this.exerciseId,
  });
  final TeacherApi api;
  final String? exerciseId;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherExerciseEditorCubit(
      content: teacherRepo<TeacherCourseContentRepository>(
        api,
        TeacherCourseContentRepositoryImpl.new,
      ),
      exerciseId: exerciseId,
    )..load(),
    child: _TeacherExerciseEditorView(api: api),
  );
}

class _TeacherExerciseEditorView extends StatefulWidget {
  const _TeacherExerciseEditorView({required this.api});
  final TeacherApi api;
  @override
  State<_TeacherExerciseEditorView> createState() =>
      _TeacherExerciseEditorViewState();
}

class _TeacherExerciseEditorViewState
    extends State<_TeacherExerciseEditorView> {
  TeacherExerciseEditorCubit get _cubit =>
      context.read<TeacherExerciseEditorCubit>();
  String? get _id => _cubit.exerciseId;
  Future<void> _settings(Map<String, dynamic>? initial) async {
    final result = await Navigator.push<dynamic>(
      context,
      teacherRoute(
        context,
        builder: (_) =>
            TeacherExerciseSettings(api: widget.api, initial: initial),
      ),
    );
    if (result != null && mounted) {
      await _cubit.opened('${teacherMap(result)['id']}');
    }
  }

  Future<void> _testcase(
    int order, {
    bool import = false,
    Map<String, dynamic>? initial,
  }) async {
    final saved = await Navigator.push<dynamic>(
      context,
      teacherRoute(
        context,
        builder: (_) => TeacherTestcaseEditor(
          api: widget.api,
          exerciseId: _id!,
          order: order,
          import: import,
          initial: initial,
        ),
      ),
    );
    // Sửa mà huỷ thì không cần tải lại
    if (mounted && (initial == null || saved != null)) {
      await _cubit.refresh();
    }
  }

  // DELETE /exercises/:id (BE xoá mềm, không chặn khi đã có bài nộp).
  Future<void> _deleteExercise() async {
    final l10n = AppLocalizations.of(context)!;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: AppListRow(
          key: const Key('teacher_exercise_delete'),
          leading: Icon(
            Icons.delete_outline,
            color: Theme.of(sheet).colorScheme.error,
          ),
          title: l10n.teacherExerciseManageDelete,
          subtitle: l10n.teacherExerciseManageDeleteHint,
          subtitleColor: Theme.of(sheet).colorScheme.error,
          onTap: () => Navigator.pop(sheet, 'delete'),
        ),
      ),
    );
    if (action != 'delete' || !mounted) return;
    final id = _id!;
    if (!await courseConfirm(
          context,
          l10n.teacherExerciseManageDeleteTitle(_cubit.title),
          l10n.teacherExerciseManageDeleteBody,
          confirm: l10n.teacherDelete,
        ) ||
        !mounted) {
      return;
    }
    final result = await _cubit.deleteExercise();
    if (!mounted || result == null) return;
    switch (result.errorOrNull) {
      case null:
        Navigator.pop(context, {'deleted': id});
      case final failure:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${l10n.teacherExerciseManageDeleteFailed}: '
              '${teacherFailureMessage(failure, l10n: l10n)}',
            ),
          ),
        );
    }
  }

  Future<void> _delete(Map<String, dynamic> testcase) async {
    final l10n = AppLocalizations.of(context)!;
    if (!await courseConfirm(
          context,
          l10n.teacherExerciseDeleteTestcaseTitle,
          l10n.teacherExerciseDeleteTestcaseBody,
          confirm: l10n.teacherDelete,
        ) ||
        !mounted) {
      return;
    }
    await _cubit.deleteTestcase('${testcase['id']}');
  }

  String _preview(dynamic value) {
    final text = '${value ?? ''}'.replaceAll(RegExp(r'\s+'), ' ');
    return text.length > 48 ? '${text.substring(0, 48)}…' : text;
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherExerciseEditorCubit, TeacherExerciseEditorState>(
        builder: _scaffold,
      );

  Widget _scaffold(BuildContext context, TeacherExerciseEditorState state) {
    final l10n = AppLocalizations.of(context)!;
    final id = _cubit.exerciseId;
    final busy = state.busy;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.teacherContentExercise),
          bottom: id == null
              ? null
              : TabBar(
                  tabs: [
                    Tab(text: l10n.teacherCourseExerciseStatement),
                    Tab(text: l10n.teacherTestcase),
                    Tab(text: l10n.teacherCourseSettings),
                    Tab(text: l10n.teacherExerciseManageSubmissionsTab),
                  ],
                ),
          actions: [
            if (id != null)
              TextButton(
                onPressed: () => Navigator.pop(context, {'id': id}),
                child: Text(l10n.teacherExercisePick),
              ),
            if (id != null)
              IconButton(
                key: const Key('teacher_exercise_more'),
                tooltip: l10n.teacherExerciseManageMore,
                onPressed: busy ? null : _deleteExercise,
                icon: const Icon(Icons.more_vert),
              ),
          ],
        ),
        body: id == null
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const CodeWebRecommendation(),
                    Text(l10n.teacherExerciseIntro),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => _settings(null),
                      child: Text(l10n.teacherExerciseCreate),
                    ),
                  ],
                ),
              )
            : TeacherLoadView<TeacherExerciseData>(
                state: state.load,
                onRetry: _cubit.load,
                builder: (context, data) {
                  final exercise = data.exercise;
                  final cases = data.testcases;
                  return TabBarView(
                    children: [
                      ListView(
                        padding: AppSpacing.paddingScreenAll,
                        children: [
                          const CodeWebRecommendation(),
                          Text(
                            '${exercise['title']}',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          AppSpacing.vGap16,
                          SelectableText('${exercise['description'] ?? ''}'),
                          TextButton(
                            onPressed: busy ? null : () => _settings(exercise),
                            child: Text(l10n.teacherEdit),
                          ),
                        ],
                      ),
                      ListView(
                        padding: AppSpacing.paddingScreenAll,
                        children: [
                          const CodeWebRecommendation(),
                          if (busy) const LinearProgressIndicator(),
                          if (state.failure case final failure?)
                            TeacherErrorView(
                              failure: failure,
                              onRetry: _cubit.refresh,
                            ),
                          TeacherSectionTitle(title: l10n.teacherTestcase),
                          if (cases.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Text(l10n.teacherExerciseNoTestcases),
                            ),
                          for (var index = 0; index < cases.length; index++)
                            Column(
                              children: [
                                const Divider(height: 1),
                                AppListRow(
                                  title:
                                      '#${index + 1}  ${_preview(cases[index]['input'])} → ${_preview(cases[index]['expected_output'])}',
                                  onTap: busy
                                      ? null
                                      : () => _testcase(
                                          index,
                                          initial: cases[index],
                                        ),
                                  subtitle: cases[index]['is_hidden'] == true
                                      ? l10n.teacherTestcaseHiddenFromStudents
                                      : l10n.teacherTestcasePublicSample,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        key: Key(
                                          'teacher_testcase_edit_$index',
                                        ),
                                        tooltip: l10n
                                            .teacherExerciseManageEditTest(
                                              index + 1,
                                            ),
                                        onPressed: busy
                                            ? null
                                            : () => _testcase(
                                                index,
                                                initial: cases[index],
                                              ),
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                      IconButton(
                                        tooltip: l10n
                                            .teacherExerciseDeleteTestcaseTooltip(
                                              index + 1,
                                            ),
                                        onPressed: busy
                                            ? null
                                            : () => _delete(cases[index]),
                                        icon: const Icon(Icons.delete_outline),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 16),
                          AppListRow(
                            onTap: busy ? null : () => _testcase(cases.length),
                            leading: const Icon(Icons.add),
                            title: l10n.teacherTestcaseAdd,
                          ),
                          AppListRow(
                            onTap: busy
                                ? null
                                : () => _testcase(cases.length, import: true),
                            leading: const Icon(Icons.file_upload_outlined),
                            title: l10n.teacherTestcaseImportMany,
                          ),
                        ],
                      ),
                      ListView(
                        padding: AppSpacing.paddingScreenAll,
                        children: [
                          const CodeWebRecommendation(),
                          TeacherKeyValue(
                            l10n.teacherExerciseFieldLanguages,
                            (exercise['language'] as List<dynamic>?)?.join(
                                  ', ',
                                ) ??
                                '',
                          ),
                          TeacherKeyValue(
                            l10n.teacherExerciseFieldTimeLimit,
                            '${exercise['time_limit'] ?? ''}',
                          ),
                          TeacherKeyValue(
                            l10n.teacherExerciseFieldMemory,
                            '${exercise['memory_limit'] ?? ''}',
                          ),
                          TeacherKeyValue(
                            l10n.teacherExerciseFieldPass,
                            '${exercise['pass_percentage'] ?? ''}%',
                          ),
                          TextButton(
                            onPressed: busy ? null : () => _settings(exercise),
                            child: Text(l10n.teacherExerciseEditSettings),
                          ),
                        ],
                      ),
                      TeacherExerciseSubmissionsTab(
                        api: widget.api,
                        exerciseId: id,
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
