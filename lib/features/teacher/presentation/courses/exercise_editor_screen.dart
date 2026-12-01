import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'course_form_widgets.dart';
import 'editors/exercise_settings.dart';
import 'editors/testcase_editor.dart';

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

  Future<void> _testcase(int order, {bool import = false}) async {
    await Navigator.push<dynamic>(
      context,
      teacherRoute(
        context,
        builder: (_) => TeacherTestcaseEditor(
          api: widget.api,
          exerciseId: _id!,
          order: order,
          import: import,
        ),
      ),
    );
    if (mounted) setState(() => _revision++);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherContentExercise),
        actions: [
          if (_id != null)
            TextButton(
              onPressed: () => Navigator.pop(context, {'id': _id}),
              child: Text(l10n.teacherExercisePick),
            ),
        ],
      ),
      body: _id == null
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      '${exercise['title']}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text('${exercise['description']}'),
                    const SizedBox(height: 12),
                    Text(
                      l10n.teacherExerciseLimits(
                        (exercise['language'] as List<dynamic>?)?.join(', ') ??
                            '',
                        '${exercise['time_limit']}',
                        '${exercise['memory_limit']}',
                      ),
                    ),
                    TextButton(
                      onPressed: () => _settings(exercise),
                      child: Text(l10n.teacherExerciseEditSettings),
                    ),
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
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text(
                          l10n.teacherExerciseTestcaseTitle(
                            index + 1,
                            cases[index]['is_hidden'] == true
                                ? l10n.teacherTestcaseHiddenFromStudents
                                : l10n.teacherTestcasePublicSample,
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: l10n.teacherExerciseDeleteTestcaseTooltip(
                            index + 1,
                          ),
                          onPressed: _busy ? null : () => _delete(cases[index]),
                          icon: const Icon(Icons.delete_outline),
                        ),
                        children: [
                          ListTile(
                            title: Text(l10n.teacherTestcaseInput),
                            subtitle: SelectableText(
                              '${cases[index]['input']}',
                            ),
                          ),
                          ListTile(
                            title: Text(l10n.teacherTestcaseExpected),
                            subtitle: SelectableText(
                              '${cases[index]['expected_output'] ?? ''}',
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _busy
                              ? null
                              : () => _testcase(cases.length),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.teacherTestcaseAdd),
                        ),
                        OutlinedButton.icon(
                          onPressed: _busy
                              ? null
                              : () => _testcase(cases.length, import: true),
                          icon: const Icon(Icons.file_upload_outlined),
                          label: Text(l10n.teacherTestcaseImportMany),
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
