import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/app_spacing.dart';

Map<String, String> teacherAttendanceLabels(AppLocalizations l10n) => {
  'present': l10n.teacherAttendancePresent,
  'absent': l10n.teacherAttendanceAbsent,
  'late': l10n.teacherAttendanceLate,
  'excused': l10n.teacherAttendanceExcused,
};

class TeacherAttendanceScreen extends StatefulWidget {
  const TeacherAttendanceScreen({
    super.key,
    required this.api,
    required this.classId,
    required this.sessionId,
    required this.title,
  });
  final TeacherApi api;
  final String classId;
  final String sessionId;
  final String title;
  @override
  State<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  late Future<List<Map<String, dynamic>>> _future;
  final _draft = <String, Map<String, dynamic>>{};
  final _saved = <String, Map<String, dynamic>>{};
  bool _dirty = false;
  bool _saving = false;
  Object? _error;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final detail = TeacherClassData(
      teacherPayload(await widget.api.get('/classes/${widget.classId}')),
    );
    if (!detail.canManage) {
      throw StateError('Lớp chỉ đọc hoặc bạn không có quyền điểm danh.');
    }
    final students = await teacherAllPages(
      widget.api,
      '/classes/${widget.classId}/students',
      'students',
    );
    final attendance = teacherList(
      await widget.api.get('/sessions/${widget.sessionId}/attendances'),
    ).map(teacherMap);
    _draft.clear();
    _saved.clear();
    for (final row in attendance) {
      final id = row['student_id']?.toString();
      if (id != null) {
        final value = <String, dynamic>{
          'student_id': id,
          'status': row['status'],
          'note': row['note'] ?? '',
        };
        _saved[id] = Map.of(value);
        _draft[id] = value;
      }
    }
    return students;
  }

  Future<void> _save(List<Map<String, dynamic>> students) async {
    final ids = students.map((s) => s['student_id']?.toString()).toSet();
    final changes = _draft.entries
        .where(
          (entry) =>
              ids.contains(entry.key) &&
              (_saved[entry.key]?['status'] != entry.value['status'] ||
                  _saved[entry.key]?['note'] != entry.value['note']),
        )
        .map((entry) => Map<String, dynamic>.of(entry.value))
        .toList();
    if (changes.isEmpty) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.api.post(
        '/sessions/${widget.sessionId}/attendances/bulk',
        data: {'attendances': changes},
      );
      if (!mounted) return;
      // A successful write is followed by a server read, never a fabricated
      // attendance count. On read failure retain the draft for reconciliation.
      final fresh = teacherList(
        await widget.api.get('/sessions/${widget.sessionId}/attendances'),
      ).map(teacherMap).toList();
      if (!mounted) return;
      setState(() {
        _saved.clear();
        for (final row in fresh) {
          final id = row['student_id'].toString();
          _saved[id] = {
            'student_id': id,
            'status': row['status'],
            'note': row['note'] ?? '',
          };
        }
        _draft
          ..clear()
          ..addEntries(
            _saved.entries.map(
              (e) => MapEntry(e.key, Map<String, dynamic>.of(e.value)),
            ),
          );
        _dirty = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.teacherAttendanceSaved),
        ),
      );
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _leave() async {
    if (_saving) return;
    final decision = await showDialog<String>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.teacherAttendanceUnsavedTitle),
          content: Text(l10n.teacherAttendanceUnsavedMessage),
          actions: [
            TextButton(
              key: const Key('attendance_unsaved_stay'),
              onPressed: () => Navigator.pop(context, 'stay'),
              child: Text(l10n.teacherScheduleKeepEditing),
            ),
            OutlinedButton(
              key: const Key('attendance_unsaved_discard'),
              onPressed: () => Navigator.pop(context, 'discard'),
              child: Text(l10n.teacherScheduleDiscard),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, 'save'),
              child: Text(l10n.teacherAttendanceSaveAndBack),
            ),
          ],
        );
      },
    );
    if (decision == 'save' && mounted) {
      await _save(await _future);
      if (!mounted || _dirty) return;
    }
    if ((decision == 'discard' || decision == 'save') && mounted) {
      setState(() => _dirty = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  void _set(String id, String status, {String? note}) {
    setState(() {
      _draft[id] = {
        'student_id': id,
        'status': status,
        'note': note ?? _draft[id]?['note'] ?? '',
      };
      _dirty = true;
    });
  }

  Future<void> _markAll(List<Map<String, dynamic>> students) async {
    if (_saving || students.isEmpty) return;
    if (_draft.values.any((row) => row['status'] != 'present')) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (dialog) {
          final l10n = AppLocalizations.of(dialog)!;
          return AlertDialog(
            title: Text(l10n.teacherAttendanceOverwriteTitle),
            content: Text(l10n.teacherAttendanceOverwriteMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: Text(l10n.teacherAttendanceMarkAll),
              ),
            ],
          );
        },
      );
      if (yes != true || !mounted) return;
    }
    if (!mounted) return;
    setState(() {
      for (final student in students) {
        final id = '${student['student_id']}';
        _draft[id] = {
          'student_id': id,
          'status': 'present',
          'note': _draft[id]?['note'] ?? '',
        };
      }
      _dirty = true;
    });
  }

  Future<void> _editNote(String id, String name) async {
    final controller = TextEditingController(
      text: '${_draft[id]?['note'] ?? ''}',
    );
    final note = await showDialog<String>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.teacherAttendanceNoteTitle(name)),
          content: TextField(
            controller: controller,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: l10n.teacherAttendanceNoteLabel,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: Text(l10n.teacherAttendanceApply),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (note != null && mounted) {
      final status = _draft[id]?['status']?.toString();
      if (status == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.teacherAttendanceSelectStatusFirst,
            ),
          ),
        );
      } else {
        _set(id, status, note: note);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labels = teacherAttendanceLabels(l10n);
    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.teacherSessionAttendance)),
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return TeacherErrorView(
                error: snapshot.error!,
                onRetry: () => setState(() {
                  _future = _load();
                }),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final students = snapshot.data!;
            final filtered = students
                .where(
                  (s) => '${s['full_name'] ?? s['user_name'] ?? ''}'
                      .toLowerCase()
                      .contains(_search.toLowerCase()),
                )
                .toList();
            return Column(
              children: [
                Container(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  padding: AppSpacing.paddingLg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        widget.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        l10n.teacherAttendanceSummary(
                              students.length,
                              _draft.length,
                            ) +
                            (_dirty ? l10n.teacherAttendanceUnsavedSuffix : ''),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _dirty
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (value) => setState(() => _search = value),
                        decoration: InputDecoration(
                          labelText: l10n.teacherAttendanceSearch,
                          prefixIcon: const Icon(Icons.search),
                        ),
                      ),
                      TextButton(
                        key: const Key('attendance_mark_all'),
                        onPressed: _saving || students.isEmpty
                            ? null
                            : () => _markAll(students),
                        child: Text(l10n.teacherAttendanceMarkAllPresent),
                      ),
                    ],
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      l10n.teacherAttendanceSaveUncertain('$_error'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                Expanded(
                  child: students.isEmpty
                      ? Center(child: Text(l10n.teacherAttendanceNoStudents))
                      : ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox.shrink(),
                          itemBuilder: (context, index) {
                            final row = filtered[index];
                            final id = row['student_id'].toString();
                            final name =
                                '${row['full_name'] ?? row['user_name'] ?? l10n.teacherStudentFallback}';
                            return Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg,
                                vertical: AppSpacing.xs,
                              ),
                              padding: AppSpacing.paddingLg,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .outlineVariant
                                      .withValues(alpha: .6),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: 18,
                                        backgroundColor: Theme.of(
                                          context,
                                        ).colorScheme.primaryContainer,
                                        foregroundColor: Theme.of(
                                          context,
                                        ).colorScheme.onPrimaryContainer,
                                        child: Text(
                                          name.isEmpty
                                              ? '?'
                                              : name.characters.first
                                                    .toUpperCase(),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          name,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      for (final entry in labels.entries)
                                        ChoiceChip(
                                          key: Key(
                                            'attendance_${id}_${entry.key}',
                                          ),
                                          selectedColor: entry.key == 'absent'
                                              ? Theme.of(
                                                  context,
                                                ).colorScheme.errorContainer
                                              : Theme.of(
                                                  context,
                                                ).colorScheme.primaryContainer,
                                          labelStyle: TextStyle(
                                            color:
                                                _draft[id]?['status'] ==
                                                    entry.key
                                                ? (entry.key == 'absent'
                                                      ? Theme.of(context)
                                                            .colorScheme
                                                            .onErrorContainer
                                                      : Theme.of(context)
                                                            .colorScheme
                                                            .onPrimaryContainer)
                                                : Theme.of(context)
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                          ),
                                          label: Text(entry.value),
                                          selected:
                                              _draft[id]?['status'] ==
                                              entry.key,
                                          onSelected: _saving
                                              ? null
                                              : (_) => _set(id, entry.key),
                                        ),
                                    ],
                                  ),
                                  TextButton.icon(
                                    onPressed: _saving
                                        ? null
                                        : () => _editNote(id, name),
                                    icon: const Icon(Icons.edit_note),
                                    label: Text(
                                      '${_draft[id]?['note'] ?? ''}'.isEmpty
                                          ? l10n.teacherAttendanceAddNote
                                          : '${_draft[id]?['note']}',
                                    ),
                                  ),
                                  if (!_draft.containsKey(id))
                                    Text(
                                      l10n.teacherAttendanceNotMarked,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const Key('attendance_save'),
                        onPressed: !_dirty || _saving
                            ? null
                            : () => _save(students),
                        child: Text(
                          _saving
                              ? l10n.teacherSaving
                              : l10n.teacherAttendanceSave,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
