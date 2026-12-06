import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/bloc/courses/teacher_quiz_editor_cubit.dart';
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

import 'course_form_widgets.dart';
import 'editors/question_editor.dart';
import 'editors/quiz_settings.dart';

class TeacherQuizEditorScreen extends StatelessWidget {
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
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherQuizEditorCubit(
      content: teacherRepo<TeacherCourseContentRepository>(
        api,
        TeacherCourseContentRepositoryImpl.new,
      ),
      quizId: quizId,
    )..load(),
    child: _TeacherQuizEditorView(
      api: api,
      courseId: courseId,
      lessonId: lessonId,
    ),
  );
}

class _TeacherQuizEditorView extends StatefulWidget {
  const _TeacherQuizEditorView({
    required this.api,
    required this.courseId,
    required this.lessonId,
  });
  final TeacherApi api;
  final String courseId;
  final String lessonId;
  @override
  State<_TeacherQuizEditorView> createState() => _TeacherQuizEditorViewState();
}

class _TeacherQuizEditorViewState extends State<_TeacherQuizEditorView> {
  TeacherQuizEditorCubit get _cubit => context.read<TeacherQuizEditorCubit>();
  String? get _id => _cubit.quizId;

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
      await _cubit.opened('${teacherMap(result)['id']}');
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
    if (mounted) await _cubit.refresh();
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
    final result = await _cubit.duplicate();
    if (mounted && result?.valueOrNull != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.teacherQuizManageDuplicated)));
    }
  }

  // DELETE /quizzes/:id: BE gỡ quiz khỏi bài học và không chặn khi đã có lượt làm,
  // nên hỏi lại kèm số lượt sẽ mất (lấy từ /statistics, lỗi thì bỏ qua).
  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final id = _id!;
    final attempts = await _cubit.deleteAttempts();
    if (!mounted) return;
    final ok = await courseConfirm(
      context,
      l10n.teacherQuizManageDeleteTitle('${_cubit.state.data?['title'] ?? ''}'),
      attempts != null && attempts > 0
          ? l10n.teacherQuizManageDeleteBodyAttempts(attempts)
          : l10n.teacherQuizManageDeleteBody,
      confirm: l10n.teacherDelete,
    );
    if (!ok || !mounted) return;
    final result = await _cubit.deleteQuiz();
    if (mounted && result != null && result.isSuccess) {
      Navigator.pop(context, {'deleted': id});
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherQuizEditorCubit, TeacherQuizEditorState>(
        builder: _scaffold,
      );

  Widget _scaffold(BuildContext context, TeacherQuizEditorState state) {
    final l10n = AppLocalizations.of(context)!;
    final id = _cubit.quizId;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherQuizEditorTitle),
        actions: [
          if (id != null)
            TextButton(
              onPressed: () => Navigator.pop(context, {'id': id}),
              child: Text(l10n.teacherQuizPick),
            ),
          if (id != null)
            IconButton(
              key: const Key('teacher_quiz_more'),
              tooltip: l10n.teacherQuizManageMore,
              onPressed: state.busy ? null : _openMenu,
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
                  Text(l10n.teacherQuizIntro),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => _configure(null),
                    child: Text(l10n.teacherQuizCreate),
                  ),
                ],
              ),
            )
          : TeacherLoadView<Map<String, dynamic>>(
              state: state.load,
              onRetry: _cubit.load,
              builder: (context, quiz) {
                final busy = state.busy;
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
                        onTap: busy ? null : () => _configure(quiz),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: TeacherKeyValue(setting.$1, setting.$2),
                        ),
                      ),
                    TextButton(
                      onPressed: busy ? null : () => _configure(quiz),
                      child: Text(l10n.teacherQuizEditSettings),
                    ),
                    if (busy) const LinearProgressIndicator(),
                    if ((state.failure, state.failedCommand) case (
                      final failure?,
                      final TeacherQuizManageAction action,
                    ))
                      TeacherNote(
                        title: action == TeacherQuizManageAction.duplicate
                            ? l10n.teacherQuizManageDuplicateFailed
                            : l10n.teacherQuizManageDeleteFailed,
                        text: teacherQuizManageFailureText(failure, l10n),
                        tone: TeacherTone.warning,
                        icon: Icons.lock_outline,
                      )
                    else if (state.failure case final failure?)
                      TeacherErrorView(
                        failure: failure,
                        onRetry: _cubit.refresh,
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
                                onTap: busy
                                    ? null
                                    : () => _question(initial: question),
                                trailing: PopupMenuButton<String>(
                                  enabled: !busy,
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
                                      await _cubit.deleteQuestion(
                                        '${question['id']}',
                                      );
                                    }
                                    if (v == 'up' || v == 'down') {
                                      await _cubit.moveQuestion(
                                        questions,
                                        index,
                                        v == 'up' ? -1 : 1,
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
                      onTap: busy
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
String teacherQuizManageFailureText(Failure failure, AppLocalizations l10n) =>
    switch (failure.code) {
      'COURSE_PENDING_REVIEW' => l10n.teacherQuizManageErrPendingReview,
      'CONTEST_QUIZ_LOCKED' ||
      'QUIZ_LOCKED_BY_CONTEST' => l10n.teacherQuizManageErrContest,
      'QUIZ_FORBIDDEN' => l10n.teacherQuizManageErrForbidden,
      'LESSON_LOCKED' => l10n.teacherQuizManageErrLessonLocked,
      _ => teacherFailureMessage(failure, l10n: l10n),
    };
