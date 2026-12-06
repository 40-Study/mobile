import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/courses/lesson_attachments_cubit.dart';
import 'package:study/features/teacher/bloc/courses/teacher_lesson_contents_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_list_row.dart';

import 'content/article_editor_screen.dart';
import 'content/article_preview.dart';
import 'content/lesson_attachments_section.dart';
import 'content/lesson_content_editor.dart';
import 'course_form_widgets.dart';

class TeacherLessonContentsScreen extends StatelessWidget {
  const TeacherLessonContentsScreen({
    super.key,
    required this.api,
    required this.courseId,
    required this.lessonId,
    required this.title,
    required this.writable,
  });
  final TeacherApi api;
  final String courseId;
  final String lessonId;
  final String title;
  final bool writable;
  @override
  Widget build(BuildContext context) {
    final content = teacherRepo<TeacherCourseContentRepository>(
      api,
      TeacherCourseContentRepositoryImpl.new,
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              TeacherLessonContentsCubit(content: content, lessonId: lessonId)
                ..load(),
        ),
        // State tài liệu tách khỏi danh sách nội dung: reload không huỷ upload;
        // đóng màn thì cubit đóng → huỷ upload đang chạy
        BlocProvider(
          create: (_) =>
              LessonAttachmentsCubit(content: content, lessonId: lessonId)
                ..load(),
        ),
      ],
      child: _TeacherLessonContentsView(
        api: api,
        courseId: courseId,
        lessonId: lessonId,
        title: title,
        writable: writable,
      ),
    );
  }
}

class _TeacherLessonContentsView extends StatefulWidget {
  const _TeacherLessonContentsView({
    required this.api,
    required this.courseId,
    required this.lessonId,
    required this.title,
    required this.writable,
  });
  final TeacherApi api;
  final String courseId;
  final String lessonId;
  final String title;
  final bool writable;
  @override
  State<_TeacherLessonContentsView> createState() =>
      _TeacherLessonContentsViewState();
}

class _TeacherLessonContentsViewState
    extends State<_TeacherLessonContentsView> {
  TeacherLessonContentsCubit get _cubit =>
      context.read<TeacherLessonContentsCubit>();
  Future<void> _edit(
    String type, {
    Map<String, dynamic>? initial,
    int order = 0,
  }) async {
    await Navigator.push<dynamic>(
      context,
      teacherRoute(
        context,
        builder: (_) => type == 'article'
            ? TeacherArticleEditorScreen(
                api: widget.api,
                lessonId: widget.lessonId,
                initial: initial,
                order: order,
              )
            : TeacherLessonContentEditor(
                api: widget.api,
                courseId: widget.courseId,
                lessonId: widget.lessonId,
                type: type,
                initial: initial,
                order: order,
              ),
      ),
    );
    if (mounted) await _cubit.refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: BlocBuilder<TeacherLessonContentsCubit, TeacherLessonContentsState>(
      builder: (context, state) => TeacherLoadView<List<Map<String, dynamic>>>(
        state: state.load,
        onRetry: _cubit.load,
        builder: (context, items) => _body(context, state, items),
      ),
    ),
  );

  Widget _body(
    BuildContext context,
    TeacherLessonContentsState state,
    List<Map<String, dynamic>> items,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: AppSpacing.paddingScreenAll,
      children: [
        if (!widget.writable)
          TeacherNote(
            text: l10n.teacherCoursesEditOnWeb,
            icon: Icons.lock_outline,
          ),
        if (state.busy) const LinearProgressIndicator(),
        if (state.failure case final failure?)
          TeacherErrorView(failure: failure, onRetry: _cubit.refresh),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(l10n.teacherLessonContentsEmpty),
          ),
        for (var index = 0; index < items.length; index++)
          Builder(
            builder: (context) {
              final item = items[index];
              final type = '${item['type']}';
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppListRow(
                    leading: Icon(teacherContentIcon(type), size: 20),
                    title: '${item['title'] ?? teacherContentName(l10n, type)}',
                    subtitle: teacherContentName(l10n, type) ?? type,
                    onTap: widget.writable
                        ? () => _edit(type, initial: item)
                        : type == 'article'
                        ? () => showDialog<void>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text(
                                '${item['title'] ?? l10n.teacherContentArticle}',
                              ),
                              content: SingleChildScrollView(
                                child: TeacherArticlePreview(
                                  body: '${item['article_body'] ?? ''}',
                                ),
                              ),
                            ),
                          )
                        : null,
                    trailing: widget.writable
                        ? PopupMenuButton<String>(
                            enabled: !state.busy,
                            tooltip: l10n.teacherLessonContentsActions,
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text(l10n.teacherEdit),
                              ),
                              PopupMenuItem(
                                value: 'up',
                                enabled: index > 0,
                                child: Text(l10n.teacherMoveUp),
                              ),
                              PopupMenuItem(
                                value: 'down',
                                enabled: index + 1 < items.length,
                                child: Text(l10n.teacherMoveDown),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(l10n.teacherLessonContentsDelete),
                              ),
                            ],
                            onSelected: (v) async {
                              if (v == 'edit') {
                                await _edit(type, initial: item);
                              }
                              if (v == 'up') {
                                await _cubit.move(items, index, -1);
                              }
                              if (v == 'down') {
                                await _cubit.move(items, index, 1);
                              }
                              if (v == 'delete' &&
                                  await courseConfirm(
                                    context,
                                    l10n.teacherLessonContentsDeleteTitle,
                                    l10n.teacherLessonContentsDeleteBody,
                                    confirm: l10n.teacherDelete,
                                  ) &&
                                  mounted) {
                                await _cubit.delete('${item['id']}');
                              }
                            },
                          )
                        : null,
                  ),
                  const Divider(height: 1),
                ],
              );
            },
          ),
        if (widget.writable)
          AppListRow(
            leading: const Icon(Icons.add),
            title: l10n.teacherLessonAddContent,
            onTap: state.busy
                ? null
                : () async {
                    final type = await showModalBottomSheet<String>(
                      context: context,
                      showDragHandle: true,
                      isScrollControlled: true,
                      builder: (context) => SafeArea(
                        // Cuộn khi màn thấp / chữ lớn
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final type in teacherContentTypes)
                                AppListRow(
                                  leading: Icon(
                                    teacherContentIcon(type),
                                    size: 20,
                                  ),
                                  title: teacherContentName(l10n, type)!,
                                  subtitle: teacherContentHint(l10n, type),
                                  onTap: () => Navigator.pop(context, type),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                    if (type != null && mounted) {
                      await _edit(type, order: items.length);
                    }
                  },
          ),
        TeacherLessonAttachmentsSection(writable: widget.writable),
      ],
    );
  }
}
