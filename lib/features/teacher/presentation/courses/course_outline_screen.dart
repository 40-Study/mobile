import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/courses/teacher_course_outline_cubit.dart';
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

import 'course_form_widgets.dart';
import 'editors/outline_item_editor.dart';
import 'lesson_contents_screen.dart';
import 'widgets/course_lesson_row.dart';
import 'widgets/course_section_card.dart';

class TeacherCourseOutlineScreen extends StatelessWidget {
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
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherCourseOutlineCubit(
      content: teacherRepo<TeacherCourseContentRepository>(
        api,
        TeacherCourseContentRepositoryImpl.new,
      ),
      courseId: courseId,
    )..load(),
    child: _TeacherCourseOutlineView(
      api: api,
      courseId: courseId,
      writable: writable,
    ),
  );
}

class _TeacherCourseOutlineView extends StatefulWidget {
  const _TeacherCourseOutlineView({
    required this.api,
    required this.courseId,
    required this.writable,
  });
  final TeacherApi api;
  final String courseId;
  final bool writable;
  @override
  State<_TeacherCourseOutlineView> createState() =>
      _TeacherCourseOutlineViewState();
}

class _TeacherCourseOutlineViewState extends State<_TeacherCourseOutlineView> {
  TeacherCourseOutlineCubit get _cubit =>
      context.read<TeacherCourseOutlineCubit>();
  bool get _busy => _cubit.state.busy;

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
          courseId: widget.courseId,
          sectionId: sectionId,
          initial: existing,
          order: count,
        ),
      ),
    );
    if (mounted) await _cubit.refresh();
  }

  Future<void> _delete(String id, String name, bool section) async {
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
      await (section ? _cubit.deleteSection(id) : _cubit.deleteLesson(id));
    }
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
    if (mounted) await _cubit.refresh();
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
          onPressed: _cubit.refresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: BlocBuilder<TeacherCourseOutlineCubit, TeacherCourseOutlineState>(
      builder: (context, state) => TeacherLoadView<List<Map<String, dynamic>>>(
        state: state.load,
        onRetry: _cubit.load,
        builder: (context, sections) => _body(context, state, sections),
      ),
    ),
  );

  Widget _body(
    BuildContext context,
    TeacherCourseOutlineState state,
    List<Map<String, dynamic>> sections,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: AppSpacing.paddingScreenAll,
      children: [
        if (!widget.writable) ...[
          TeacherNote(
            text: l10n.teacherCoursesEditOnWeb,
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
        if (state.busy) const LinearProgressIndicator(),
        if (state.failure case final failure?)
          TeacherErrorView(failure: failure, onRetry: _cubit.refresh),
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
            if (!widget.writable || state.busy) return;
            if (to > from) to--;
            if (from != to) _cubit.moveSection(sections, from, to);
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
                    busy: state.busy,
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
                              '${section['id']}',
                              '${section['title']}',
                              true,
                            ),
                            up: index > 0
                                ? () => _cubit.moveSection(
                                    sections,
                                    index,
                                    index - 1,
                                  )
                                : null,
                            down: index + 1 < sections.length
                                ? () => _cubit.moveSection(
                                    sections,
                                    index,
                                    index + 1,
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
                                    '${lessons[lessonIndex]['id']}',
                                    '${lessons[lessonIndex]['title']}',
                                    false,
                                  ),
                                  up: lessonIndex > 0
                                      ? () => _cubit.moveLesson(
                                          '${section['id']}',
                                          lessons,
                                          lessonIndex,
                                          lessonIndex - 1,
                                        )
                                      : null,
                                  down: lessonIndex + 1 < lessons.length
                                      ? () => _cubit.moveLesson(
                                          '${section['id']}',
                                          lessons,
                                          lessonIndex,
                                          lessonIndex + 1,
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
            onTap: state.busy ? null : () => _edit(count: sections.length),
            leading: const Icon(Icons.add),
            title: l10n.teacherOutlineAddSection,
          ),
      ],
    );
  }
}
