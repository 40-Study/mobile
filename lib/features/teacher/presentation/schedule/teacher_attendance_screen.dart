import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_session_phase.dart';
import 'package:study/features/teacher/presentation/widgets/student_attendance_tile.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_attendance_strip.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_bottom_bar.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/theme/theme.dart';

class TeacherAttendanceScreen extends StatefulWidget {
  const TeacherAttendanceScreen({
    super.key,
    required this.api,
    required this.classId,
    required this.sessionId,
    required this.title,
    this.sessionDate,
    this.startTime,
    this.endTime,
    this.onSaved,
    this.now = DateTime.now,
  });
  final TeacherApi api;
  final String classId;
  final String sessionId;
  final String title;
  final String? sessionDate;
  final String? startTime;
  final String? endTime;
  final VoidCallback? onSaved;
  final DateTime Function() now;
  @override
  State<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  static const _searchThreshold = 8;

  late Future<List<Map<String, dynamic>>> _future;
  final _draft = <String, Map<String, dynamic>>{};
  final _saved = <String, Map<String, dynamic>>{};
  bool get _dirty => _edits().isNotEmpty;
  bool _saving = false;
  bool _leavePromptOpen = false;
  // Dòng server đổi khi đang sửa; phải chọn trước khi ghi
  final _conflicts = <String>{};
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
      throw const FormatException(
        'Lớp chỉ đọc hoặc bạn không có quyền điểm danh.',
      );
    }
    final session = teacherPayload(
      await widget.api.get(
        '/classes/${widget.classId}/sessions/${widget.sessionId}',
      ),
    );
    final start = teacherSessionTime(
      session['date'] ?? widget.sessionDate,
      session['start_time'] ?? widget.startTime,
    );
    if (start == null || widget.now().isBefore(start)) {
      throw const FormatException(
        'Chỉ có thể điểm danh từ giờ bắt đầu buổi học.',
      );
    }
    if (![
          'scheduled',
          'in_progress',
          'completed',
        ].contains(session['status']) ||
        session['teacher_role'] == 'assistant') {
      throw const FormatException(
        'Buổi học hiện không cho phép sửa điểm danh.',
      );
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
          'id': row['id'],
          'status': row['status'],
          'note': row['note'] ?? '',
        };
        _saved[id] = Map.of(value);
        _draft[id] = value;
      }
    }
    return students;
  }

  Map<String, Map<String, dynamic>> _edits() {
    final changes = <String, Map<String, dynamic>>{};
    for (final entry in _draft.entries) {
      final saved = _saved[entry.key];
      final patch = <String, dynamic>{
        if (saved?['status'] != entry.value['status'])
          'status': entry.value['status'],
        if ((saved?['note'] ?? '') != entry.value['note'])
          'note': entry.value['note'],
      };
      if (patch.isNotEmpty) changes[entry.key] = patch;
    }
    return changes;
  }

  Future<bool> _save(List<Map<String, dynamic>> students) async {
    if (_saving) return false;
    if (!_dirty) {
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Điểm danh đã được lưu.')));
      return true;
    }
    final ids = students.map((s) => s['student_id']?.toString()).toSet();
    setState(() {
      _saving = true;
      _error = null;
    });
    var writeAttempted = false;
    try {
      final path = '/sessions/${widget.sessionId}/attendances';
      await _reconcile(detectConflicts: true);
      if (!mounted) return false;
      if (_conflicts.isNotEmpty) {
        throw FormatException(
          '${_conflicts.length} học viên vừa được cập nhật ở nơi khác. '
          'Chọn kết quả muốn giữ rồi lưu lại.',
        );
      }
      final pending = _edits().entries.where(
        (entry) => ids.contains(entry.key),
      );
      final newRows = [
        for (final entry in pending)
          if (!_saved.containsKey(entry.key))
            {
              'student_id': entry.key,
              'status': _draft[entry.key]?['status'],
              'note': _draft[entry.key]?['note'] ?? '',
            },
      ];
      if (newRows.isNotEmpty) {
        writeAttempted = true;
        await widget.api.post('$path/bulk', data: {'attendances': newRows});
      }
      for (final entry in pending) {
        final saved = _saved[entry.key];
        if (saved == null) continue;
        final id = saved['id'];
        if (id == null)
          throw const FormatException(
            'Thiếu mã bản ghi điểm danh. Vui lòng tải lại.',
          );
        writeAttempted = true;
        await widget.api.put('$path/$id', data: entry.value);
      }

      if (!mounted) return false;
      await _reconcile();
      if (!mounted) return false;
      if (_dirty) {
        throw const FormatException('Máy chủ chưa xác nhận tất cả thay đổi.');
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.teacherAttendanceSaved)),
      );
      return true;
    } catch (error) {
      if (writeAttempted && mounted) {
        try {
          await _reconcile();
        } catch (_) {
          // Preserve the draft until the server is reachable again.
        }
      }
      if (mounted) setState(() => _error = error);
      return false;
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        if (writeAttempted) widget.onSaved?.call();
      }
    }
  }

  Future<void> _reconcile({bool detectConflicts = false}) async {
    final fresh = teacherList(
      await widget.api.get('/sessions/${widget.sessionId}/attendances'),
    );
    if (!mounted) return;
    final edits = _edits();
    final before = Map.of(_saved);
    setState(() {
      _saved
        ..clear()
        ..addEntries(
          fresh
              .where((row) => row['student_id'] != null)
              .map(
                (row) => MapEntry(row['student_id'].toString(), {
                  ...row,
                  'note': row['note'] ?? '',
                }),
              ),
        );
      if (detectConflicts) {
        for (final id in edits.keys) {
          final server = _saved[id]?['status'];
          if (server != before[id]?['status'] &&
              server != _draft[id]?['status']) {
            _conflicts.add(id);
          }
        }
      }
      final merged = Map.of(_saved);
      for (final entry in edits.entries) {
        final basis = _saved[entry.key] ?? _draft[entry.key]!;
        merged[entry.key] = {...basis, ...entry.value};
      }
      _draft
        ..clear()
        ..addAll(merged);
    });
  }

  Future<void> _leave() async {
    if (_saving || _leavePromptOpen) return;
    _leavePromptOpen = true;
    final decision = await showDialog<String>(
      context: context,
      builder: (context) => const _UnsavedAttendanceDialog(),
    );
    _leavePromptOpen = false;
    if (!mounted) return;
    if (decision == 'discard') {
      setState(() {
        _draft
          ..clear()
          ..addAll(_saved);
        _conflicts.clear();
        _error = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã khôi phục điểm danh đã lưu. Nhấn Quay lại để rời.'),
        ),
      );
    } else if (decision == 'save' && await _save(await _future) && mounted) {
      Navigator.pop(context);
    }
  }

  void _resolve(String id, {required bool keepServer}) => setState(() {
    _conflicts.remove(id);
    if (keepServer) {
      final saved = _saved[id];
      saved == null ? _draft.remove(id) : _draft[id] = Map.of(saved);
    }
    if (_conflicts.isEmpty) _error = null;
  });

  Widget _conflictNotice(String id, String name) {
    final cs = Theme.of(context).colorScheme;
    String label(Object? status) =>
        AttendanceStatusX.fromApi(status?.toString()).label;
    final server = label(_saved[id]?['status']);
    final mine = label(_draft[id]?['status']);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cs.tertiaryContainer,
        borderRadius: AppRadius.borderMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$name vừa được cập nhật thành $server.',
            style: TextStyle(color: cs.onTertiaryContainer),
          ),
          Wrap(
            children: [
              TextButton(
                onPressed: _saving
                    ? null
                    : () => _resolve(id, keepServer: true),
                child: Text('Giữ $server'),
              ),
              TextButton(
                onPressed: _saving
                    ? null
                    : () => _resolve(id, keepServer: false),
                child: Text('Đổi thành $mine'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Chạm lại trạng thái chưa lưu để về "Chưa đánh dấu"
  void _toggle(String id, String status) {
    if (_draft[id]?['status'] != status) {
      _set(id, status);
    } else if (!_saved.containsKey(id)) {
      setState(() => _draft.remove(id));
    }
  }

  void _set(String id, String status, {String? note}) {
    setState(() {
      _draft[id] = {
        'student_id': id,
        'status': status,
        'note': note ?? _draft[id]?['note'] ?? '',
      };
    });
  }

  // Chỉ điền bạn chưa đánh dấu, không đè Vắng/Muộn/Có phép
  void _markAll(List<Map<String, dynamic>> students) {
    if (_saving) return;
    final added = [
      for (final student in students)
        if (student['student_id']?.toString() case final String id
            when AttendanceStatusX.fromApi(_draft[id]?['status']?.toString()) ==
                AttendanceStatus.unmarked)
          id,
    ];
    if (added.isEmpty) return;
    final previous = {for (final id in added) id: _draft[id]};
    setState(() {
      for (final id in added) {
        _draft[id] = {
          'student_id': id,
          'status': 'present',
          'note': _draft[id]?['note'] ?? '',
        };
      }
    });
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Đã đánh dấu có mặt ${added.length} bạn. Chưa lưu.'),
          action: SnackBarAction(
            label: 'Hoàn tác',
            onPressed: () {
              if (!mounted || _saving) return;
              setState(() {
                for (final entry in previous.entries) {
                  // Giữ dòng giáo viên đã sửa hoặc đã lưu sau đó
                  if (_saved.containsKey(entry.key) ||
                      _draft[entry.key]?['status'] != 'present') {
                    continue;
                  }
                  final old = entry.value;
                  old == null
                      ? _draft.remove(entry.key)
                      : _draft[entry.key] = old;
                }
              });
            },
          ),
        ),
      );
  }

  String _studentName(Map<String, dynamic> student) =>
      '${student['full_name'] ?? student['user_name'] ?? 'Học viên'}';

  String get _scheduleLabel {
    final rawDate = widget.sessionDate?.trim() ?? '';
    final date = DateTime.tryParse(rawDate.split('T').first);
    final weekday = date == null
        ? ''
        : date.weekday == DateTime.sunday
        ? context.l10n.teacherWeekdaySunday
        : context.l10n.teacherWeekdayNumber('${date.weekday + 1}');
    final start = teacherTime(widget.startTime);
    final end = teacherTime(widget.endTime);
    return [
      if (date != null)
        '$weekday, ${DateFormat('dd/MM/yyyy').format(date)}'
      else if (rawDate.isNotEmpty)
        rawDate,
      if (start.isNotEmpty && end.isNotEmpty) '$start–$end',
    ].join(' • ');
  }

  String _studentIdentifier(Map<String, dynamic> student) {
    final username = '${student['user_name'] ?? ''}'.trim();
    return username.isNotEmpty && username != _studentName(student)
        ? username
        : '';
  }

  Future<void> _editNote(String id, String name) async {
    final status = _draft[id]?['status']?.toString();
    if (status == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.teacherAttendanceSelectStatusFirst),
        ),
      );
      return;
    }
    var draftNote = '${_draft[id]?['note'] ?? ''}';
    final note = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.teacherAttendanceNoteTitle('$name')),
        scrollable: true,
        content: TextFormField(
          initialValue: draftNote,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: context.l10n.teacherAttendanceNoteLabel,
          ),
          onChanged: (value) => draftNote = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, draftNote),
            child: Text(context.l10n.teacherAttendanceApply),
          ),
        ],
      ),
    );
    if (note != null && mounted) {
      _set(id, status, note: note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final scheduleLabel = _scheduleLabel;
    Widget page({required Widget body, Widget? footer}) => Scaffold(
      appBar: AppBar(title: Text(context.l10n.teacherSessionAttendance)),
      body: body,
      bottomNavigationBar: footer,
    );

    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return page(
              body: TeacherErrorView(
                error: snapshot.error!,
                onRetry: () => setState(() {
                  _future = _load();
                }),
              ),
            );
          }
          if (!snapshot.hasData) {
            return page(body: const Center(child: CircularProgressIndicator()));
          }
          final students = snapshot.data!;
          int countOf(AttendanceStatus status) => students
              .where(
                (student) =>
                    AttendanceStatusX.fromApi(
                      _draft[student['student_id']?.toString()]?['status']
                          ?.toString(),
                    ) ==
                    status,
              )
              .length;
          final marked = students.length - countOf(AttendanceStatus.unmarked);
          final progress = '$marked/${students.length}';
          final dirty = _dirty;
          final showSearch = students.length >= _searchThreshold;
          final filtered = !showSearch || _search.isEmpty
              ? students
              : students.where((student) {
                  return _studentName(
                        student,
                      ).toLowerCase().contains(_search) ||
                      _studentIdentifier(
                        student,
                      ).toLowerCase().contains(_search);
                }).toList();
          return page(
            body: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.title.replaceAll(' · ', ' • '),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (scheduleLabel.isNotEmpty)
                          Text(
                            scheduleLabel,
                            style: theme.textTheme.bodyMedium,
                          ),
                        AppSpacing.vGap16,
                        TeacherAttendanceStrip(
                          detailed: true,
                          counts: TeacherAttendanceCounts(
                            total: students.length,
                            present: countOf(AttendanceStatus.present),
                            late: countOf(AttendanceStatus.late),
                            excused: countOf(AttendanceStatus.excused),
                            absent: countOf(AttendanceStatus.absent),
                          ),
                        ),
                        if (marked < students.length) ...[
                          AppSpacing.vGap8,
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              onPressed: _saving
                                  ? null
                                  : () => _markAll(students),
                              icon: const Icon(Icons.done_all),
                              label: Text(
                                marked == 0
                                    ? 'Đánh dấu cả lớp có mặt'
                                    : 'Có mặt ${students.length - marked} bạn còn lại',
                              ),
                            ),
                          ),
                        ],
                        if (showSearch) ...[
                          AppSpacing.vGap12,
                          TextField(
                            onChanged: (value) => setState(
                              () => _search = value.trim().toLowerCase(),
                            ),
                            decoration: InputDecoration(
                              labelText: context.l10n.teacherAttendanceSearch,
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        students.isEmpty
                            ? context.l10n.teacherAttendanceNoStudents
                            : 'Không tìm thấy học viên.',
                      ),
                    ),
                  )
                else
                  DecoratedSliver(
                    decoration: BoxDecoration(color: cs.surfaceContainerLowest),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const Divider(
                        height: 1,
                        indent: AppSpacing.lg,
                        endIndent: AppSpacing.lg,
                      ),
                      itemBuilder: (context, index) {
                        final row = filtered[index];
                        final id = row['student_id'].toString();
                        final name = _studentName(row);
                        final status = _draft[id]?['status']?.toString();
                        final tile = StudentAttendanceTile(
                          name: name,
                          identifier: _studentIdentifier(row).isEmpty
                              ? null
                              : _studentIdentifier(row),
                          status: AttendanceStatusX.fromApi(status),
                          note: _draft[id]?['note']?.toString(),
                          isDisabled: _saving,
                          onStatusChanged: (value) =>
                              _toggle(id, value.apiValue),
                          onNoteEdit: () => _editNote(id, name),
                        );
                        if (!_conflicts.contains(id)) return tile;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [_conflictNotice(id, name), tile],
                        );
                      },
                    ),
                  ),
              ],
            ),
            footer: TeacherBottomBar(
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        'Chưa xác nhận lưu được.\n'
                        '${teacherErrorMessage(_error!)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.error,
                        ),
                      ),
                    ),
                  )
                else if (dirty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Text('Chưa lưu', style: theme.textTheme.bodySmall),
                  ),
                FilledButton(
                  onPressed: _saving || (marked == 0 && !dirty)
                      ? null
                      : () => _save(students),
                  child: Text(
                    _saving
                        ? context.l10n.teacherSaving
                        : 'Lưu điểm danh ($progress)',
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _UnsavedAttendanceDialog extends StatelessWidget {
  const _UnsavedAttendanceDialog();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Dialog(
      insetPadding: AppSpacing.paddingXl,
      constraints: const BoxConstraints(maxWidth: 400),
      child: SingleChildScrollView(
        padding: AppSpacing.paddingXl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              namesRoute: true,
              child: Text(
                context.l10n.teacherAttendanceUnsavedTitle,
                style: theme.textTheme.titleLarge,
              ),
            ),
            AppSpacing.vGap8,
            Text(
              'Bạn có muốn lưu lại kết quả điểm danh trước khi '
              'quay lại chi tiết buổi học không? Bỏ thay đổi sẽ khôi phục '
              'điểm danh đã lưu và ở lại màn hình này.',
              style: theme.textTheme.bodyMedium,
            ),
            AppSpacing.vGap24,
            FilledButton(
              onPressed: () => Navigator.pop(context, 'save'),
              child: Text(
                context.l10n.teacherAttendanceSaveAndBack,
                textAlign: TextAlign.center,
              ),
            ),
            AppSpacing.vGap8,
            FilledButton(
              onPressed: () => Navigator.pop(context, 'discard'),
              style: FilledButton.styleFrom(
                backgroundColor: cs.errorContainer,
                foregroundColor: cs.onErrorContainer,
              ),
              child: Text(
                context.l10n.teacherScheduleDiscard,
                textAlign: TextAlign.center,
              ),
            ),
            AppSpacing.vGap8,
            TextButton(
              onPressed: () => Navigator.pop(context, 'stay'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text(
                context.l10n.teacherScheduleKeepEditing,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
