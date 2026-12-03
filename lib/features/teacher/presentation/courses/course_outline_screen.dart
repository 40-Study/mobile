import 'package:flutter/material.dart';
import 'package:study/ui/components/app_list_row.dart';
import 'package:study/features/teacher/data/course_rules.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'course_form_widgets.dart';
import 'editors/outline_item_editor.dart';
import 'lesson_contents_screen.dart';
import 'widgets/course_section_card.dart';
import 'widgets/course_lesson_row.dart';

class TeacherCourseOutlineScreen extends StatefulWidget {
  const TeacherCourseOutlineScreen({
    super.key,
    required this.api,
    required this.courseId,
    required this.writable,
  });
  final TeacherApi api;
  final String courseId;
  final bool writable;
  @override
  State<TeacherCourseOutlineScreen> createState() =>
      _TeacherCourseOutlineScreenState();
}

class _TeacherCourseOutlineScreenState
    extends State<TeacherCourseOutlineScreen> {
  int _revision = 0;
  bool _busy = false;
  Object? _error;
  String get _path => '/courses/${widget.courseId}/sections/';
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

  Future<void> _edit({
    Map<String, dynamic>? section,
    Map<String, dynamic>? lesson,
    String? sectionId,
    int count = 0,
  }) async {
    final isLesson = sectionId != null;
    final existing = isLesson ? lesson : section;
    await Navigator.push<dynamic>(
      context,
      teacherRoute(
        context,
        builder: (_) => OutlineItemEditor(
          api: widget.api,
          path: isLesson ? '/sections/$sectionId/lessons/' : _path,
          updatePath: isLesson
              ? '/lessons/${lesson?['id']}'
              : '$_path${section?['id']}',
          lesson: isLesson,
          initial: existing,
          order: count,
        ),
      ),
    );
    if (mounted) setState(() => _revision++);
  }

  Future<void> _delete(String path, String name, bool section) async {
    final l10n = AppLocalizations.of(context)!;
    if (await courseConfirm(
          context,
          section
              ? l10n.teacherOutlineDeleteSectionTitle
              : l10n.teacherOutlineDeleteLessonTitle,
          section
              ? l10n.teacherOutlineDeleteSectionBody(name)
              : l10n.teacherOutlineDeleteLessonBody(name),
          confirm: l10n.teacherDelete,
        ) &&
        mounted) {
      await _mutate(() => widget.api.delete(path));
    }
  }

  Future<void> _move(
    List<Map<String, dynamic>> items,
    int from,
    int to,
    String path,
  ) async {
    final reordered = List<Map<String, dynamic>>.of(items);
    reordered.insert(to, reordered.removeAt(from));
    await _mutate(
      () => widget.api.put(path, data: teacherCourseReorder(reordered)),
    );
  }

  Future<void> _openLesson(Map<String, dynamic> lesson) async {
    await Navigator.push<dynamic>(
      context,
      teacherRoute(
        context,
        builder: (_) => TeacherLessonContentsScreen(
          api: widget.api,
          courseId: widget.courseId,
          lessonId: '${lesson['id']}',
          title: '${lesson['title']}',
          writable: widget.writable,
        ),
      ),
    );
    if (mounted) setState(() => _revision++);
  }

  Widget _controls({
    required VoidCallback edit,
    required VoidCallback remove,
    VoidCallback? add,
    VoidCallback? up,
    VoidCallback? down,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return PopupMenuButton<String>(
      tooltip: l10n.teacherOutlineActions,
      enabled: !_busy,
      onSelected: (v) {
        switch (v) {
          case 'add':
            add?.call();
          case 'edit':
            edit();
          case 'delete':
            remove();
          case 'up':
            up?.call();
          case 'down':
            down?.call();
        }
      },
      itemBuilder: (_) => [
        if (add != null)
          PopupMenuItem(
            value: 'add',
            child: Text(l10n.teacherOutlineAddLessonToSection),
          ),
        PopupMenuItem(value: 'edit', child: Text(l10n.teacherOutlineEditInfo)),
        PopupMenuItem(
          value: 'up',
          enabled: up != null,
          child: Text(l10n.teacherMoveUp),
        ),
        PopupMenuItem(
          value: 'down',
          enabled: down != null,
          child: Text(l10n.teacherMoveDown),
        ),
        PopupMenuItem(value: 'delete', child: Text(l10n.teacherDelete)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
    appBar: AppBar(
      title: Text(AppLocalizations.of(context)!.teacherCourseOutline),
      actions: [
        IconButton(
          tooltip: AppLocalizations.of(context)!.reload,
          onPressed: () => setState(() => _revision++),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: TeacherAsyncView<dynamic>(
      key: ValueKey(_revision),
      load: () => widget.api.get(_path),
      builder: (context, raw) {
        final sections = teacherList(raw, keys: const ['sections']);
        final cs = Theme.of(context).colorScheme;
        final tt = Theme.of(context).textTheme;
        final l10n = AppLocalizations.of(context)!;
        return ListView(
          padding: AppSpacing.paddingScreenAll,
          children: [
            if (!widget.writable) ...[
              TeacherNote(
                text: l10n.teacherOutlineReadOnlyBody,
                icon: Icons.lock_outline,
              ),
              AppSpacing.vGap24,
            ],
            if (sections.isNotEmpty) ...[
              Text(
                l10n.teacherOutlineSummary(
                  sections.length,
                  sections.fold<int>(
                    0,
                    (total, section) =>
                        total + teacherList(section['lessons']).length,
                  ),
                ),
                style: tt.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              AppSpacing.vGap8,
              Text(
                widget.writable
                    ? l10n.teacherOutlineHintWritable
                    : l10n.teacherOutlineHintReadOnly,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              AppSpacing.vGap24,
            ],
            if (_busy) const LinearProgressIndicator(),
            if (_error != null)
              TeacherErrorView(
                error: _error!,
                onRetry: () => setState(() => _revision++),
              ),
            if (sections.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.teacherOutlineEmpty),
              ),
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorder: (from, to) {
                if (!widget.writable || _busy) return;
                if (to > from) to--;
                if (from != to) _move(sections, from, to, '${_path}reorder');
              },
              children: [
                for (var index = 0; index < sections.length; index++)
                  Builder(
                    key: ValueKey(sections[index]['id']),
                    builder: (context) {
                      final section = sections[index];
                      final lessons = teacherList(section['lessons']);
                      return CourseSectionCard(
                        section: section,
                        index: index,
                        lessonCount: lessons.length,
                        writable: widget.writable,
                        busy: _busy,
                        onAddLesson: () => _edit(
                          sectionId: '${section['id']}',
                          count: lessons.length,
                        ),
                        controls: widget.writable
                            ? _controls(
                                add: () => _edit(
                                  sectionId: '${section['id']}',
                                  count: lessons.length,
                                ),
                                edit: () => _edit(section: section),
                                remove: () => _delete(
                                  '$_path${section['id']}',
                                  '${section['title']}',
                                  true,
                                ),
                                up: index > 0
                                    ? () => _move(
                                        sections,
                                        index,
                                        index - 1,
                                        '${_path}reorder',
                                      )
                                    : null,
                                down: index + 1 < sections.length
                                    ? () => _move(
                                        sections,
                                        index,
                                        index + 1,
                                        '${_path}reorder',
                                      )
                                    : null,
                              )
                            : null,
                        lessonRows: [
                          for (
                            var lessonIndex = 0;
                            lessonIndex < lessons.length;
                            lessonIndex++
                          )
                            CourseLessonRow(
                              lesson: lessons[lessonIndex],
                              index: lessonIndex,
                              onOpen: () => _openLesson(lessons[lessonIndex]),
                              controls: widget.writable
                                  ? _controls(
                                      edit: () => _edit(
                                        lesson: lessons[lessonIndex],
                                        sectionId: '${section['id']}',
                                      ),
                                      remove: () => _delete(
                                        '/lessons/${lessons[lessonIndex]['id']}',
                                        '${lessons[lessonIndex]['title']}',
                                        false,
                                      ),
                                      up: lessonIndex > 0
                                          ? () => _move(
                                              lessons,
                                              lessonIndex,
                                              lessonIndex - 1,
                                              '/sections/${section['id']}/lessons/reorder',
                                            )
                                          : null,
                                      down: lessonIndex + 1 < lessons.length
                                          ? () => _move(
                                              lessons,
                                              lessonIndex,
                                              lessonIndex + 1,
                                              '/sections/${section['id']}/lessons/reorder',
                                            )
                                          : null,
                                    )
                                  : null,
                            ),
                        ],
                      );
                    },
                  ),
              ],
            ),
            if (widget.writable)
              AppListRow(
                onTap: _busy ? null : () => _edit(count: sections.length),
                leading: const Icon(Icons.add),
                title: l10n.teacherOutlineAddSection,
              ),
          ],
        );
      },
    ),
  );
}
