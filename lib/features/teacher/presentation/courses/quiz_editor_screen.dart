import 'package:flutter/material.dart';
import 'package:study/ui/components/app_list_row.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/theme/theme.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'course_form_widgets.dart';
import 'editors/quiz_settings.dart';
import 'editors/question_editor.dart';

class TeacherQuizEditorScreen extends StatefulWidget {
  const TeacherQuizEditorScreen({
    super.key,
    required this.api,
    required this.courseId,
    required this.lessonId,
    this.quizId,
  });
  final TeacherApi api;
  final String courseId;
  final String lessonId;
  final String? quizId;
  @override
  State<TeacherQuizEditorScreen> createState() =>
      _TeacherQuizEditorScreenState();
}

class _TeacherQuizEditorScreenState extends State<TeacherQuizEditorScreen> {
  late String? _id = widget.quizId;
  int _revision = 0;
  Object? _error;
  bool _busy = false;

  // Tên quiz lần tải gần nhất, dùng cho hộp xác nhận xoá.
  String _title = '';

  // Lỗi nhân bản / xoá: hiện thành ghi chú "Không ... được" trên danh sách.
  (String, String)? _manageError;
  Future<void> _configure(Map<String, dynamic>? quiz) async {
    final result = await Navigator.push<dynamic>(
      context,
      teacherRoute(
        context,
        builder: (_) => TeacherQuizSettings(
          api: widget.api,
          courseId: widget.courseId,
          lessonId: widget.lessonId,
          initial: quiz,
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _id = '${teacherMap(result)['id']}';
        _revision++;
      });
    }
  }

  Future<void> _question({Map<String, dynamic>? initial, int order = 0}) async {
    await Navigator.push<dynamic>(
      context,
      teacherRoute(
        context,
        builder: (_) => TeacherQuestionEditor(
          api: widget.api,
          quizId: _id!,
          initial: initial,
          order: order,
        ),
      ),
    );
    if (mounted) setState(() => _revision++);
  }

  Future<void> _mutate(Future<dynamic> Function() mutation) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await mutation();
      if (mounted) setState(() => _revision++);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openMenu() async {
    final l10n = AppLocalizations.of(context)!;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppListRow(
              key: const Key('teacher_quiz_duplicate'),
              leading: const Icon(Icons.copy_outlined),
              title: l10n.teacherQuizManageDuplicate,
              subtitle: l10n.teacherQuizManageDuplicateHint,
              onTap: () => Navigator.pop(sheet, 'duplicate'),
            ),
            const Divider(height: 1),
            AppListRow(
              key: const Key('teacher_quiz_delete'),
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(sheet).colorScheme.error,
              ),
              title: l10n.teacherQuizManageDelete,
              subtitle: l10n.teacherQuizManageDeleteHint,
              subtitleColor: Theme.of(sheet).colorScheme.error,
              onTap: () => Navigator.pop(sheet, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'duplicate') await _duplicate();
    if (action == 'delete') await _delete();
  }

  // POST /quizzes/:id/duplicate → mở luôn bản sao (BE thêm " (Copy)" vào tên).
  Future<void> _duplicate() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _manageError = null;
    });
    try {
      final copy = teacherMap(await widget.api.post('/quizzes/$_id/duplicate'));
      if (!mounted) return;
      final id = copy['id'];
      if (id != null) {
        setState(() {
          _id = '$id';
          _revision++;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.teacherQuizManageDuplicated)),
        );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _manageError = (
            l10n.teacherQuizManageDuplicateFailed,
            teacherQuizManageError(error, l10n),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // DELETE /quizzes/:id: BE gỡ quiz khỏi bài học và không chặn khi đã có lượt làm,
  // nên hỏi lại kèm số lượt sẽ mất (lấy từ /statistics, lỗi thì bỏ qua).
  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final id = _id!;
    setState(() {
      _busy = true;
      _manageError = null;
    });
    int? attempts;
    try {
      final stats = teacherMap(await widget.api.get('/quizzes/$id/statistics'));
      attempts = (stats['total_attempts'] as num?)?.toInt();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _busy = false);
    final ok = await courseConfirm(
      context,
      l10n.teacherQuizManageDeleteTitle(_title),
      attempts != null && attempts > 0
          ? l10n.teacherQuizManageDeleteBodyAttempts(attempts)
          : l10n.teacherQuizManageDeleteBody,
      confirm: l10n.teacherDelete,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.api.delete('/quizzes/$id');
      if (mounted) Navigator.pop(context, {'deleted': id});
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _manageError = (
            l10n.teacherQuizManageDeleteFailed,
            teacherQuizManageError(error, l10n),
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherQuizEditorTitle),
        actions: [
          if (_id != null)
            TextButton(
              onPressed: () => Navigator.pop(context, {'id': _id}),
              child: Text(l10n.teacherQuizPick),
            ),
          if (_id != null)
            IconButton(
              key: const Key('teacher_quiz_more'),
              tooltip: l10n.teacherQuizManageMore,
              onPressed: _busy ? null : _openMenu,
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
                  Text(l10n.teacherQuizIntro),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => _configure(null),
                    child: Text(l10n.teacherQuizCreate),
                  ),
                ],
              ),
            )
          : TeacherAsyncView<dynamic>(
              key: ValueKey(_revision),
              load: () => widget.api.get('/quizzes/$_id'),
              builder: (context, raw) {
                final quiz = teacherMap(raw);
                _title = '${quiz['title'] ?? ''}';
                final questions = teacherList(quiz['questions']);
                return ListView(
                  padding: AppSpacing.paddingScreenAll,
                  children: [
                    Text(
                      '${quiz['title']}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    for (final setting in <(String, String)>[
                      (
                        l10n.teacherCourseQuizTime,
                        quiz['time_limit_minutes'] == null
                            ? l10n.teacherQuizUnlimited
                            : l10n.teacherLessonMinutes(
                                '${quiz['time_limit_minutes']}',
                              ),
                      ),
                      (
                        l10n.teacherCourseQuizPass,
                        '${quiz['pass_percentage'] ?? 0}%',
                      ),
                      (
                        l10n.teacherCourseQuizAttempts,
                        '${quiz['max_attempts'] ?? l10n.teacherQuizUnlimited}',
                      ),
                    ])
                      InkWell(
                        onTap: _busy ? null : () => _configure(quiz),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: TeacherKeyValue(setting.$1, setting.$2),
                        ),
                      ),
                    TextButton(
                      onPressed: _busy ? null : () => _configure(quiz),
                      child: Text(l10n.teacherQuizEditSettings),
                    ),
                    if (_busy) const LinearProgressIndicator(),
                    if (_manageError case (final title, final text))
                      TeacherNote(
                        title: title,
                        text: text,
                        tone: TeacherTone.warning,
                        icon: Icons.lock_outline,
                      ),
                    if (_error != null)
                      TeacherErrorView(
                        error: _error!,
                        onRetry: () => setState(() => _revision++),
                      ),
                    if (questions.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(l10n.teacherQuizNoQuestions),
                      ),
                    for (var index = 0; index < questions.length; index++)
                      Builder(
                        builder: (context) {
                          final question = questions[index];
                          final type = question['question_type'];
                          final correct = teacherList(question['answers'])
                              .where((answer) => answer['is_correct'] == true)
                              .map((answer) => '${answer['answer_text']}')
                              .join(' · ');
                          return Column(
                            children: [
                              const Divider(height: 1),
                              AppListRow(
                                title:
                                    '${index + 1}. ${question['question_text']}',
                                subtitle: l10n.teacherQuizQuestionMeta(
                                  '${question['points']}',
                                  '${teacherQuestionTypeName(l10n, type?.toString()) ?? type}',
                                ),
                                onTap: _busy
                                    ? null
                                    : () => _question(initial: question),
                                trailing: PopupMenuButton<String>(
                                  enabled: !_busy,
                                  tooltip: l10n.teacherQuizQuestionActions,
                                  itemBuilder: (_) => [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text(l10n.teacherQuizEditQuestion),
                                    ),
                                    PopupMenuItem(
                                      value: 'up',
                                      enabled: index > 0,
                                      child: Text(l10n.teacherMoveUp),
                                    ),
                                    PopupMenuItem(
                                      value: 'down',
                                      enabled: index + 1 < questions.length,
                                      child: Text(l10n.teacherMoveDown),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text(
                                        l10n.teacherQuizDeleteQuestion,
                                      ),
                                    ),
                                  ],
                                  onSelected: (v) async {
                                    if (v == 'edit') {
                                      await _question(initial: question);
                                    }
                                    if (v == 'delete' &&
                                        await courseConfirm(
                                          context,
                                          l10n.teacherQuizDeleteQuestionTitle,
                                          l10n.teacherQuizDeleteQuestionBody,
                                          confirm: l10n.teacherDelete,
                                        )) {
                                      await _mutate(
                                        () => widget.api.delete(
                                          '/quizzes/$_id/questions/${question['id']}',
                                        ),
                                      );
                                    }
                                    if (v == 'up' || v == 'down') {
                                      final ids = questions
                                          .map((q) => '${q['id']}')
                                          .toList();
                                      ids.insert(
                                        index + (v == 'up' ? -1 : 1),
                                        ids.removeAt(index),
                                      );
                                      await _mutate(
                                        () => widget.api.put(
                                          '/quizzes/$_id/questions/reorder',
                                          data: {'question_ids': ids},
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                              if (correct.isNotEmpty)
                                AppListRow(
                                  leading: const Icon(Icons.check, size: 18),
                                  title: correct,
                                ),
                              if (question['explanation'] != null)
                                AppListRow(
                                  title: l10n.teacherQuizExplanation(
                                    '${question['explanation']}',
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    const SizedBox(height: 16),
                    AppListRow(
                      onTap: _busy
                          ? null
                          : () => _question(order: questions.length),
                      leading: const Icon(Icons.add),
                      title: l10n.teacherQuizAddQuestion,
                    ),
                  ],
                );
              },
            ),
    );
  }
}

/// Câu báo lỗi nhân bản / xoá quiz theo mã BE (quiz_handler.go, course_edit_lock.go).
String teacherQuizManageError(Object error, AppLocalizations l10n) =>
    switch (teacherErrorCode(error)) {
      'COURSE_PENDING_REVIEW' => l10n.teacherQuizManageErrPendingReview,
      'CONTEST_QUIZ_LOCKED' ||
      'QUIZ_LOCKED_BY_CONTEST' => l10n.teacherQuizManageErrContest,
      'QUIZ_FORBIDDEN' => l10n.teacherQuizManageErrForbidden,
      'LESSON_LOCKED' => l10n.teacherQuizManageErrLessonLocked,
      _ => teacherErrorMessage(error, l10n: l10n),
    };
