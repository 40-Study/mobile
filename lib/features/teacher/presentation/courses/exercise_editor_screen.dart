import 'package:flutter/material.dart';
import 'package:study/ui/components/app_list_row.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/theme/theme.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/code_web_recommendation.dart';
import 'course_form_widgets.dart';
import 'editors/exercise_settings.dart';
import 'editors/testcase_editor.dart';
import 'exercise_submissions.dart';

class TeacherExerciseEditorScreen extends StatefulWidget {
  const TeacherExerciseEditorScreen({
    super.key,
    required this.api,
    this.exerciseId,
  });
  final TeacherApi api;
  final String? exerciseId;
  @override
  State<TeacherExerciseEditorScreen> createState() =>
      _TeacherExerciseEditorScreenState();
}

class _TeacherExerciseEditorScreenState
    extends State<TeacherExerciseEditorScreen> {
  late String? _id = widget.exerciseId;
  int _revision = 0;
  bool _busy = false;
  Object? _error;

  // Tên bài lần tải gần nhất, dùng cho hộp xác nhận xoá.
  String _title = '';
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
      setState(() {
        _id = '${teacherMap(result)['id']}';
        _revision++;
      });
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
      setState(() => _revision++);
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
          l10n.teacherExerciseManageDeleteTitle(_title),
          l10n.teacherExerciseManageDeleteBody,
          confirm: l10n.teacherDelete,
        ) ||
        !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.api.delete('/exercises/$id');
      if (mounted) Navigator.pop(context, {'deleted': id});
    } catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${l10n.teacherExerciseManageDeleteFailed}: '
              '${teacherErrorMessage(error, l10n: l10n)}',
            ),
          ),
        );
      }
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
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.api.delete('/exercises/$_id/testcases/${testcase['id']}');
      if (mounted) setState(() => _revision++);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _preview(dynamic value) {
    final text = '${value ?? ''}'.replaceAll(RegExp(r'\s+'), ' ');
    return text.length > 48 ? '${text.substring(0, 48)}…' : text;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.teacherContentExercise),
          bottom: _id == null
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
            if (_id != null)
              TextButton(
                onPressed: () => Navigator.pop(context, {'id': _id}),
                child: Text(l10n.teacherExercisePick),
              ),
            if (_id != null)
              IconButton(
                key: const Key('teacher_exercise_more'),
                tooltip: l10n.teacherExerciseManageMore,
                onPressed: _busy ? null : _deleteExercise,
                icon: const Icon(Icons.more_vert),
              ),
          ],
        ),
        body: _id == null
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
            : TeacherAsyncView<dynamic>(
                key: ValueKey(_revision),
                load: () async {
                  final results = await Future.wait([
                    widget.api.get('/exercises/$_id'),
                    widget.api.get('/exercises/$_id/testcases'),
                  ]);
                  return {
                    'exercise': teacherMap(results[0]),
                    'testcases': teacherList(
                      results[1],
                      keys: const ['test_cases', 'testcases'],
                    ),
                  };
                },
                builder: (context, raw) {
                  final exercise = Map<String, dynamic>.from(
                    raw['exercise'] as Map,
                  );
                  final cases = teacherList(raw['testcases']);
                  _title = '${exercise['title'] ?? ''}';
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
                            onPressed: _busy ? null : () => _settings(exercise),
                            child: Text(l10n.teacherEdit),
                          ),
                        ],
                      ),
                      ListView(
                        padding: AppSpacing.paddingScreenAll,
                        children: [
                          const CodeWebRecommendation(),
                          if (_busy) const LinearProgressIndicator(),
                          if (_error != null)
                            TeacherErrorView(
                              error: _error!,
                              onRetry: () => setState(() => _revision++),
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
                                  onTap: _busy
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
                                        onPressed: _busy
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
                                        onPressed: _busy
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
                            onTap: _busy ? null : () => _testcase(cases.length),
                            leading: const Icon(Icons.add),
                            title: l10n.teacherTestcaseAdd,
                          ),
                          AppListRow(
                            onTap: _busy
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
                            onPressed: _busy ? null : () => _settings(exercise),
                            child: Text(l10n.teacherExerciseEditSettings),
                          ),
                        ],
                      ),
                      TeacherExerciseSubmissionsTab(
                        api: widget.api,
                        exerciseId: _id!,
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
