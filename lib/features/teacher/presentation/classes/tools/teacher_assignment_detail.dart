import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:study/theme/app_spacing.dart';

import '../../../data/teacher_api.dart';
import '../../../data/teacher_preview_api.dart';
import '../../widgets/teacher_widgets.dart';
import 'assignment_format.dart';
import 'teacher_assignment_records.dart';
import 'tool_form.dart';

class TeacherAssignmentDetail extends StatefulWidget {
  const TeacherAssignmentDetail({
    super.key,
    required this.api,
    required this.id,
    required this.canWrite,
  });
  final TeacherApi api;
  final String id;
  final bool canWrite;
  @override
  State<TeacherAssignmentDetail> createState() =>
      _TeacherAssignmentDetailState();
}

/// Pager to swipe between assignments in a list.
class TeacherAssignmentPager extends StatefulWidget {
  const TeacherAssignmentPager({
    super.key,
    required this.api,
    required this.assignmentIds,
    required this.initialIndex,
    required this.canWrite,
  });
  final TeacherApi api;
  final List<String> assignmentIds;
  final int initialIndex;
  final bool canWrite;

  @override
  State<TeacherAssignmentPager> createState() => _TeacherAssignmentPagerState();
}

class _TeacherAssignmentPagerState extends State<TeacherAssignmentPager> {
  late final PageController _controller;
  late int _currentIndex;
  bool _anyChanged = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope<bool>(
    canPop: !_anyChanged,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && _anyChanged) Navigator.of(context).pop(true);
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          'Bài tập ${_currentIndex + 1}/${widget.assignmentIds.length}',
        ),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.assignmentIds.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, index) {
          final id = widget.assignmentIds[index];
          return _AssignmentDetailContent(
            key: ValueKey(id),
            api: widget.api,
            id: id,
            canWrite: widget.canWrite,
            onChanged: () => _anyChanged = true,
          );
        },
      ),
    ),
  );
}

/// Internal content widget for assignment detail, used by both single and pager.
class _AssignmentDetailContent extends StatefulWidget {
  const _AssignmentDetailContent({
    super.key,
    required this.api,
    required this.id,
    required this.canWrite,
    this.onChanged,
  });
  final TeacherApi api;
  final String id;
  final bool canWrite;
  final VoidCallback? onChanged;

  @override
  State<_AssignmentDetailContent> createState() =>
      _AssignmentDetailContentState();
}

class _TeacherAssignmentDetailState extends State<TeacherAssignmentDetail> {
  int revision = 0;
  bool busy = false;
  bool changed = false;
  bool get canWrite => widget.canWrite && widget.api is! TeacherPreviewApi;

  void _markChanged() {
    if (!mounted) return;
    setState(() {
      changed = true;
      revision++;
    });
  }

  Future<void> mutate(String action) async {
    if (!await teacherToolConfirm(
      context,
      action == 'publish'
          ? context.l10n.teacherAssignmentPublishConfirm
          : context.l10n.teacherAssignmentUnpublishConfirm,
    )) {
      return;
    }
    if (!mounted || busy) return;
    setState(() => busy = true);
    try {
      await widget.api.post('/assignments/${widget.id}/$action');
      _markChanged();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(teacherErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _edit(Map<String, dynamic> assignment) async {
    final startsAt = DateTime.tryParse('${assignment['start_time']}');
    final endsAt = DateTime.tryParse('${assignment['end_time']}');
    final saved = await teacherToolForm(
      context,
      title: 'Chỉnh sửa bài tập',
      sectionTitles: {
        context.l10n.teacherAssignmentFieldTitle:
            context.l10n.teacherAssignmentFieldContent,
        context.l10n.teacherAssignmentFieldStarterCode:
            context.l10n.teacherExerciseFieldStarter,
        context.l10n.teacherClassStart: 'Thời gian nộp',
      },
      rawFields: {context.l10n.teacherAssignmentFieldStarterCode},
      multilineFields: {
        context.l10n.teacherAssignmentFieldContent,
        context.l10n.teacherAssignmentFieldStarterCode,
      },
      dateFields: {
        context.l10n.teacherClassStart,
        context.l10n.teacherAssignmentFieldDeadline,
      },
      requiredExistingDates: {
        if (startsAt != null) context.l10n.teacherClassStart,
        if (endsAt != null) context.l10n.teacherAssignmentFieldDeadline,
      },
      fields: {
        context.l10n.teacherAssignmentFieldTitle:
            '${assignment['title'] ?? ''}',
        context.l10n.teacherAssignmentFieldContent:
            '${assignment['description'] ?? ''}',
        context.l10n.teacherAssignmentFieldStarterCode:
            '${assignment['starter_code'] ?? ''}',
        context.l10n.teacherClassStart: startsAt?.toIso8601String() ?? '',
        context.l10n.teacherAssignmentFieldDeadline:
            endsAt?.toIso8601String() ?? '',
      },
      validate: (values) {
        if (values[context.l10n.teacherAssignmentFieldTitle]!.length < 3 ||
            values[context.l10n.teacherAssignmentFieldContent]!.isEmpty) {
          return context.l10n.teacherAssignmentEditInvalid;
        }
        return teacherAssignmentDateError(
          values[context.l10n.teacherClassStart]!,
          values[context.l10n.teacherAssignmentFieldDeadline]!,
          l10n: context.l10n,
        );
      },
      save: (values) async {
        final start = DateTime.tryParse(
          values[context.l10n.teacherClassStart]!,
        );
        final end = DateTime.tryParse(
          values[context.l10n.teacherAssignmentFieldDeadline]!,
        );
        await widget.api.put(
          '/assignments/${widget.id}',
          data: {
            'title': values[context.l10n.teacherAssignmentFieldTitle],
            'description': values[context.l10n.teacherAssignmentFieldContent],
            'starter_code':
                values[context.l10n.teacherAssignmentFieldStarterCode],
            if (start != null &&
                (startsAt == null || !start.isAtSameMomentAs(startsAt)))
              'start_time': start.toUtc().toIso8601String(),
            if (end != null &&
                (endsAt == null || !end.isAtSameMomentAs(endsAt)))
              'end_time': end.toUtc().toIso8601String(),
          },
        );
      },
    );
    if (saved) _markChanged();
  }

  @override
  Widget build(BuildContext context) => PopScope<bool>(
    canPop: !changed && !busy,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && changed && !busy) Navigator.of(context).pop(true);
    },
    child: Scaffold(
      appBar: AppBar(title: Text(context.l10n.teacherAssignmentDetailTitle)),
      body: TeacherAsyncView<Map<String, dynamic>>(
        key: ValueKey(revision),
        load: () async =>
            toolPayload(await widget.api.get('/assignments/${widget.id}')),
        builder: (context, a) {
          final theme = Theme.of(context);
          final languages = a['language'];
          final published = a['is_published'] == true;
          return ListView(
            padding: AppSpacing.paddingLg,
            children: [
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: AppSpacing.paddingLg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${a['title'] ?? 'Bài tập'}',
                        style: theme.textTheme.headlineSmall,
                      ),
                      AppSpacing.vGap8,
                      Text(
                        published
                            ? context.l10n.teacherAssignmentPublished
                            : context.l10n.teacherAssignmentDraft,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: published
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        teacherAssignmentDeadline(context.l10n, a['end_time']),
                      ),
                      if (a['start_time'] != null)
                        Text(
                          context.l10n.teacherContestStart(
                            '${teacherAssignmentLocalTime(a['start_time'])}',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (!canWrite)
                Text(
                  widget.api is TeacherPreviewApi
                      ? 'Dữ liệu mẫu · Chỉ xem'
                      : context.l10n.teacherClassReadOnly,
                ),
              if (canWrite) ...[
                AppSpacing.vGap12,
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    FilledButton(
                      onPressed: busy
                          ? null
                          : () => mutate(published ? 'unpublish' : 'publish'),
                      child: Text(
                        published
                            ? context.l10n.teacherAssignmentUnpublish
                            : context.l10n.teacherAssignmentPublish,
                      ),
                    ),
                    OutlinedButton(
                      onPressed: busy ? null : () => _edit(a),
                      child: Text(context.l10n.teacherAssignmentEdit),
                    ),
                  ],
                ),
              ],
              AppSpacing.vGap12,
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.inbox_outlined),
                title: Text(context.l10n.teacherAssignmentSubmissionList),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => teacherPush<void>(
                  context,
                  TeacherAssignmentRecords(
                    api: widget.api,
                    id: widget.id,
                    tests: false,
                    canWrite: false,
                  ),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.rule_outlined),
                title: const Text('Bộ kiểm thử'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => teacherPush<void>(
                  context,
                  TeacherAssignmentRecords(
                    api: widget.api,
                    id: widget.id,
                    tests: true,
                    canWrite: canWrite,
                    canViewHidden:
                        widget.canWrite || widget.api is TeacherPreviewApi,
                  ),
                ),
              ),
              const Divider(),
              AppSpacing.vGap12,
              Text(
                context.l10n.teacherAssignmentFieldContent,
                style: theme.textTheme.titleMedium,
              ),
              AppSpacing.vGap8,
              if (a['difficulty'] != null)
                Text(
                  'Độ khó: ${teacherAssignmentDifficulty(context.l10n, a['difficulty'])}',
                ),
              if (languages is List && languages.isNotEmpty)
                Text(
                  context.l10n.teacherAssignmentLanguages(
                    '${languages.join(', ')}',
                  ),
                ),
              if (a['description'] case final String description
                  when description.trim().isNotEmpty)
                SelectableText(description)
              else
                const Text('Chưa có mô tả bài tập.'),
            ],
          );
        },
      ),
    ),
  );
}

class _AssignmentDetailContentState extends State<_AssignmentDetailContent> {
  int revision = 0;
  bool busy = false;
  bool get canWrite => widget.canWrite && widget.api is! TeacherPreviewApi;

  void _markChanged() {
    if (!mounted) return;
    setState(() => revision++);
    widget.onChanged?.call();
  }

  Future<void> mutate(String action) async {
    if (!await teacherToolConfirm(
      context,
      action == 'publish'
          ? context.l10n.teacherAssignmentPublishConfirm
          : context.l10n.teacherAssignmentUnpublishConfirm,
    )) {
      return;
    }
    if (!mounted || busy) return;
    setState(() => busy = true);
    try {
      await widget.api.post('/assignments/${widget.id}/$action');
      _markChanged();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(teacherErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _edit(Map<String, dynamic> assignment) async {
    final startsAt = DateTime.tryParse('${assignment['start_time']}');
    final endsAt = DateTime.tryParse('${assignment['end_time']}');
    final saved = await teacherToolForm(
      context,
      title: 'Chỉnh sửa bài tập',
      sectionTitles: {
        context.l10n.teacherAssignmentFieldTitle:
            context.l10n.teacherAssignmentFieldContent,
        context.l10n.teacherAssignmentFieldStarterCode:
            context.l10n.teacherExerciseFieldStarter,
        context.l10n.teacherClassStart: 'Thời gian nộp',
      },
      rawFields: {context.l10n.teacherAssignmentFieldStarterCode},
      multilineFields: {
        context.l10n.teacherAssignmentFieldContent,
        context.l10n.teacherAssignmentFieldStarterCode,
      },
      dateFields: {
        context.l10n.teacherClassStart,
        context.l10n.teacherAssignmentFieldDeadline,
      },
      requiredExistingDates: {
        if (startsAt != null) context.l10n.teacherClassStart,
        if (endsAt != null) context.l10n.teacherAssignmentFieldDeadline,
      },
      fields: {
        context.l10n.teacherAssignmentFieldTitle:
            '${assignment['title'] ?? ''}',
        context.l10n.teacherAssignmentFieldContent:
            '${assignment['description'] ?? ''}',
        context.l10n.teacherAssignmentFieldStarterCode:
            '${assignment['starter_code'] ?? ''}',
        context.l10n.teacherClassStart: startsAt?.toIso8601String() ?? '',
        context.l10n.teacherAssignmentFieldDeadline:
            endsAt?.toIso8601String() ?? '',
      },
      validate: (values) {
        if (values[context.l10n.teacherAssignmentFieldTitle]!.length < 3 ||
            values[context.l10n.teacherAssignmentFieldContent]!.isEmpty) {
          return context.l10n.teacherAssignmentEditInvalid;
        }
        return teacherAssignmentDateError(
          values[context.l10n.teacherClassStart]!,
          values[context.l10n.teacherAssignmentFieldDeadline]!,
          l10n: context.l10n,
        );
      },
      save: (values) async {
        final start = DateTime.tryParse(
          values[context.l10n.teacherClassStart]!,
        );
        final end = DateTime.tryParse(
          values[context.l10n.teacherAssignmentFieldDeadline]!,
        );
        await widget.api.put(
          '/assignments/${widget.id}',
          data: {
            'title': values[context.l10n.teacherAssignmentFieldTitle],
            'description': values[context.l10n.teacherAssignmentFieldContent],
            'starter_code':
                values[context.l10n.teacherAssignmentFieldStarterCode],
            if (start != null &&
                (startsAt == null || !start.isAtSameMomentAs(startsAt)))
              'start_time': start.toUtc().toIso8601String(),
            if (end != null &&
                (endsAt == null || !end.isAtSameMomentAs(endsAt)))
              'end_time': end.toUtc().toIso8601String(),
          },
        );
      },
    );
    if (saved) _markChanged();
  }

  @override
  Widget build(BuildContext context) => TeacherAsyncView<Map<String, dynamic>>(
    key: ValueKey(revision),
    load: () async =>
        toolPayload(await widget.api.get('/assignments/${widget.id}')),
    builder: (context, a) {
      final theme = Theme.of(context);
      final languages = a['language'];
      final published = a['is_published'] == true;
      return ListView(
        padding: AppSpacing.paddingLg,
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: AppSpacing.paddingLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${a['title'] ?? 'Bài tập'}',
                    style: theme.textTheme.headlineSmall,
                  ),
                  AppSpacing.vGap8,
                  Text(
                    published
                        ? context.l10n.teacherAssignmentPublished
                        : context.l10n.teacherAssignmentDraft,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: published
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(teacherAssignmentDeadline(context.l10n, a['end_time'])),
                  if (a['start_time'] != null)
                    Text(
                      context.l10n.teacherContestStart(
                        '${teacherAssignmentLocalTime(a['start_time'])}',
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (!canWrite)
            Text(
              widget.api is TeacherPreviewApi
                  ? 'Dữ liệu mẫu · Chỉ xem'
                  : context.l10n.teacherClassReadOnly,
            ),
          if (canWrite) ...[
            AppSpacing.vGap12,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                FilledButton(
                  onPressed: busy
                      ? null
                      : () => mutate(published ? 'unpublish' : 'publish'),
                  child: Text(
                    published
                        ? context.l10n.teacherAssignmentUnpublish
                        : context.l10n.teacherAssignmentPublish,
                  ),
                ),
                OutlinedButton(
                  onPressed: busy ? null : () => _edit(a),
                  child: Text(context.l10n.teacherAssignmentEdit),
                ),
              ],
            ),
          ],
          AppSpacing.vGap12,
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.inbox_outlined),
            title: Text(context.l10n.teacherAssignmentSubmissionList),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => teacherPush<void>(
              context,
              TeacherAssignmentRecords(
                api: widget.api,
                id: widget.id,
                tests: false,
                canWrite: false,
              ),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.rule_outlined),
            title: const Text('Bộ kiểm thử'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => teacherPush<void>(
              context,
              TeacherAssignmentRecords(
                api: widget.api,
                id: widget.id,
                tests: true,
                canWrite: canWrite,
                canViewHidden:
                    widget.canWrite || widget.api is TeacherPreviewApi,
              ),
            ),
          ),
          const Divider(),
          AppSpacing.vGap12,
          Text(
            context.l10n.teacherAssignmentFieldContent,
            style: theme.textTheme.titleMedium,
          ),
          AppSpacing.vGap8,
          if (a['difficulty'] != null)
            Text(
              'Độ khó: ${teacherAssignmentDifficulty(context.l10n, a['difficulty'])}',
            ),
          if (languages is List && languages.isNotEmpty)
            Text(
              context.l10n.teacherAssignmentLanguages(
                '${languages.join(', ')}',
              ),
            ),
          if (a['description'] case final String description
              when description.trim().isNotEmpty)
            SelectableText(description)
          else
            const Text('Chưa có mô tả bài tập.'),
        ],
      );
    },
  );
}
