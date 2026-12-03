import 'package:flutter/material.dart';
import 'package:study/ui/components/app_list_row.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/theme/theme.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/features/teacher/data/lesson_attachments_controller.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

import 'content/article_editor_screen.dart';
import 'content/article_preview.dart';
import 'content/lesson_attachments_section.dart';
import 'content/lesson_content_editor.dart';
import 'course_form_widgets.dart';

class TeacherLessonContentsScreen extends StatefulWidget {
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
  State<TeacherLessonContentsScreen> createState() =>
      _TeacherLessonContentsScreenState();
}

class _TeacherLessonContentsScreenState
    extends State<TeacherLessonContentsScreen> {
  int _revision = 0;
  bool _busy = false;
  Object? _error;
  // State tài liệu nằm ngoài TeacherAsyncView: reload không huỷ upload
  late final _attachments = TeacherAttachmentsController(
    api: widget.api,
    lessonId: widget.lessonId,
  )..load();

  @override
  void dispose() {
    _attachments.dispose();
    super.dispose();
  }

  String get _path => '/lessons/${widget.lessonId}/contents/';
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
    if (mounted) setState(() => _revision++);
  }

  Future<void> _mutate(Future<dynamic> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      if (mounted) setState(() => _revision++);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _move(
    List<Map<String, dynamic>> items,
    int index,
    int offset,
  ) async {
    final reordered = List<Map<String, dynamic>>.of(items);
    reordered.insert(index + offset, reordered.removeAt(index));
    await _mutate(
      () => widget.api.put(
        '${_path}reorder',
        data: teacherCourseReorder(reordered),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: TeacherAsyncView<dynamic>(
      key: ValueKey(_revision),
      load: () => widget.api.get(_path),
      builder: (context, raw) {
        final items = teacherList(raw, keys: const ['contents']);
        final l10n = AppLocalizations.of(context)!;
        return ListView(
          padding: AppSpacing.paddingScreenAll,
          children: [
            if (!widget.writable)
              TeacherNote(
                text: l10n.teacherLessonContentsReadOnly,
                icon: Icons.lock_outline,
              ),
            if (_busy) const LinearProgressIndicator(),
            if (_error != null)
              TeacherErrorView(
                error: _error!,
                onRetry: () => setState(() => _revision++),
              ),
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
                        title:
                            '${item['title'] ?? teacherContentName(l10n, type)}',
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
                                enabled: !_busy,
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
                                    child: Text(
                                      l10n.teacherLessonContentsDelete,
                                    ),
                                  ),
                                ],
                                onSelected: (v) async {
                                  if (v == 'edit') {
                                    await _edit(type, initial: item);
                                  }
                                  if (v == 'up') await _move(items, index, -1);
                                  if (v == 'down') await _move(items, index, 1);
                                  if (v == 'delete' &&
                                      await courseConfirm(
                                        context,
                                        l10n.teacherLessonContentsDeleteTitle,
                                        l10n.teacherLessonContentsDeleteBody,
                                        confirm: l10n.teacherDelete,
                                      ) &&
                                      mounted) {
                                    await _mutate(
                                      () => widget.api.delete(
                                        '$_path${item['id']}',
                                      ),
                                    );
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
                onTap: _busy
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
                        if (type != null && mounted)
                          await _edit(type, order: items.length);
                      },
              ),
            TeacherLessonAttachmentsSection(
              controller: _attachments,
              writable: widget.writable,
            ),
          ],
        );
      },
    ),
  );
}
