import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/theme/theme.dart';

/// Nội dung đã dạy. Buổi tự hoàn tất theo giờ nên màn này chỉ ghi notes.
class TeacherSessionNotesScreen extends StatefulWidget {
  const TeacherSessionNotesScreen({
    super.key,
    required this.api,
    required this.classId,
    required this.sessionId,
    required this.className,
    required this.date,
    this.onAttendanceSaved,
    this.now = DateTime.now,
  });
  final DateTime Function() now;

  final TeacherApi api;
  final String classId;
  final String sessionId;
  final String className;
  final String date;
  final VoidCallback? onAttendanceSaved;

  @override
  State<TeacherSessionNotesScreen> createState() =>
      _TeacherSessionNotesScreenState();
}

class _TeacherSessionNotesScreenState extends State<TeacherSessionNotesScreen> {
  late Future<_SessionCompleteData> _future;
  final _notesController = TextEditingController();
  bool _saving = false;
  Object? _error;
  String _savedNotes = '';
  bool get _dirty => _notesController.text != _savedNotes;

  @override
  void initState() {
    super.initState();
    _future = _load();
    _notesController.addListener(_onNotesChanged);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _onNotesChanged() {
    setState(() {});
  }

  Future<_SessionCompleteData> _load() async {
    // Load session details
    final session = teacherPayload(
      await widget.api.get(
        '/classes/${widget.classId}/sessions/${widget.sessionId}',
      ),
    );

    // Load attendance summary
    final attendance = teacherList(
      await widget.api.get('/sessions/${widget.sessionId}/attendances'),
    ).map(teacherMap).toList();

    // Load students để biết tổng số
    final students = await teacherAllPages(
      widget.api,
      '/classes/${widget.classId}/students',
      'students',
    );

    // Calculate stats
    final studentIds = students
        .map((s) => s['student_id']?.toString())
        .whereType<String>()
        .toSet();
    final markedIds = <String>{};
    var excused = 0;
    var present = 0;
    var late = 0;
    var absent = 0;
    for (final a in attendance) {
      final id = a['student_id']?.toString();
      if (id == null || !studentIds.contains(id) || !markedIds.add(id))
        continue;
      switch (a['status']) {
        case 'present':
          present++;
        case 'late':
          late++;
        case 'excused':
          excused++;
        case 'absent':
          absent++;
      }
    }
    final unmarked = studentIds.length - markedIds.length;

    // Duration
    final startTime = session['start_time']?.toString() ?? '00:00';
    final endTime = session['end_time']?.toString() ?? '00:00';
    final duration = _calculateDuration(startTime, endTime);

    // Pre-fill notes if exists
    final existingNotes = session['notes']?.toString() ?? '';
    if (mounted && !_dirty) {
      _savedNotes = existingNotes;
      _notesController.text = existingNotes;
    }

    return _SessionCompleteData(
      session: session,
      totalStudents: students.length,
      present: present,
      excused: excused,
      late: late,
      absent: absent,
      unmarked: unmarked,
      duration: duration,
    );
  }

  int _calculateDuration(String start, String end) {
    final startParts = start.split(':');
    final endParts = end.split(':');
    final startMin =
        (int.tryParse(startParts.first) ?? 0) * 60 +
        (int.tryParse(startParts.length > 1 ? startParts[1] : '0') ?? 0);
    final endMin =
        (int.tryParse(endParts.first) ?? 0) * 60 +
        (int.tryParse(endParts.length > 1 ? endParts[1] : '0') ?? 0);
    return endMin > startMin ? endMin - startMin : 0;
  }

  Future<void> _save() async {
    if (_saving) return;
    final notes = _notesController.text;
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await widget.api.put(
        '/classes/${widget.classId}/sessions/${widget.sessionId}',
        data: {'notes': notes},
      );

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã lưu nội dung đã dạy.')));
      setState(() => _savedNotes = notes);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context, true);
      });
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || _saving || !_dirty) return;
        final discard = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: const Text('Bỏ nội dung chưa lưu?'),
            content: const Text('Nội dung đã nhập sẽ bị mất.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const Text('Tiếp tục chỉnh'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: const Text('Bỏ thay đổi'),
              ),
            ],
          ),
        );
        if (discard == true && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Nội dung đã dạy')),
        body: FutureBuilder<_SessionCompleteData>(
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

            final data = snapshot.data!;
            final status = data.session['status'];
            final date = DateTime.tryParse(widget.date.split('T').first);
            final dateLabel = date == null
                ? widget.date
                : DateFormat('dd/MM/yyyy').format(date);
            if (status == 'cancelled') {
              return const Center(child: Text('Buổi dạy đã được hủy.'));
            }
            final hours = data.duration ~/ 60;
            final mins = data.duration % 60;
            final durationText = hours > 0
                ? '$hours giờ${mins > 0 ? ' $mins phút' : ''}'
                : '$mins phút';

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: AppSpacing.paddingScreenAll,
                    children: [
                      // Session info
                      Text(
                        widget.className,
                        style: tt.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        dateLabel,
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      AppSpacing.vGap24,

                      // Duration card (read-only)
                      Container(
                        padding: AppSpacing.paddingLg,
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: AppRadius.borderMd,
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.schedule, color: cs.onPrimaryContainer),
                            AppSpacing.hGap12,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Thời lượng buổi dạy',
                                    style: tt.bodySmall?.copyWith(
                                      color: cs.onPrimaryContainer.withValues(
                                        alpha: 0.8,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    durationText,
                                    style: tt.titleMedium?.copyWith(
                                      color: cs.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.vGap16,

                      // Attendance summary
                      Text(
                        'Tóm tắt điểm danh',
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      AppSpacing.vGap8,
                      _AttendanceSummaryCard(
                        present: data.present,
                        excused: data.excused,
                        late: data.late,
                        absent: data.absent,
                        unmarked: data.unmarked,
                      ),
                      if (data.unmarked > 0) ...[
                        AppSpacing.vGap8,
                        Container(
                          padding: AppSpacing.paddingMd,
                          decoration: BoxDecoration(
                            color: cs.tertiaryContainer,
                            borderRadius: AppRadius.borderSm,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.warning_amber_outlined,
                                color: cs.onTertiaryContainer,
                                size: 20,
                              ),
                              AppSpacing.hGap8,
                              Expanded(
                                child: Text(
                                  'Còn ${data.unmarked} học viên chưa điểm danh',
                                  style: tt.bodySmall?.copyWith(
                                    color: cs.onTertiaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      TextButton(
                        onPressed: _saving
                            ? null
                            : () async {
                                await teacherPush<void>(
                                  context,
                                  TeacherAttendanceScreen(
                                    onSaved: widget.onAttendanceSaved,
                                    api: widget.api,
                                    classId: widget.classId,
                                    sessionId: widget.sessionId,
                                    title: widget.className,
                                    sessionDate: widget.date,
                                    startTime: data.session['start_time']
                                        ?.toString(),
                                    endTime: data.session['end_time']
                                        ?.toString(),
                                    now: widget.now,
                                  ),
                                );
                                if (mounted)
                                  setState(() {
                                    _future = _load();
                                  });
                              },
                        child: const Text('Xem / sửa điểm danh'),
                      ),
                      AppSpacing.vGap24,

                      // Notes input
                      Text(
                        'Nội dung đã dạy',
                        style: tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      AppSpacing.vGap8,
                      TextField(
                        controller: _notesController,
                        readOnly: _saving,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Mô tả nội dung đã dạy trong buổi học...',
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.borderMd,
                          ),
                        ),
                      ),
                      if (_dirty)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            'Chưa lưu',
                            style: tt.labelSmall?.copyWith(color: cs.primary),
                          ),
                        ),

                      if (_error != null) ...[
                        AppSpacing.vGap16,
                        Text(
                          teacherErrorMessage(_error!),
                          style: tt.bodySmall?.copyWith(color: cs.error),
                        ),
                      ],
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: AppSpacing.paddingLg,
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _saving || !_dirty ? null : _save,
                        child: Text(_saving ? 'Đang lưu…' : 'Lưu nội dung'),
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

class _SessionCompleteData {
  const _SessionCompleteData({
    required this.session,
    required this.totalStudents,
    required this.present,
    required this.excused,
    required this.late,
    required this.absent,
    required this.unmarked,
    required this.duration,
  });

  final Map<String, dynamic> session;
  final int totalStudents;
  final int present;
  final int excused;
  final int late;
  final int absent;
  final int unmarked;
  final int duration;
}

class _AttendanceSummaryCard extends StatelessWidget {
  const _AttendanceSummaryCard({
    required this.present,
    required this.excused,
    required this.late,
    required this.absent,
    required this.unmarked,
  });

  final int present;
  final int excused;
  final int late;
  final int absent;
  final int unmarked;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Wrap(
        spacing: AppSpacing.xl,
        runSpacing: AppSpacing.md,
        children: [
          _StatItem(label: 'Có mặt', value: present, color: cs.secondary),
          _StatItem(label: 'Muộn', value: late, color: cs.onTertiaryContainer),
          _StatItem(label: 'Vắng', value: absent, color: cs.error),
          if (excused > 0)
            _StatItem(
              label: 'Có phép',
              value: excused,
              color: Theme.of(context).colorScheme.primary,
            ),
          if (unmarked > 0)
            _StatItem(
              label: 'Chưa',
              value: unmarked,
              color: cs.onSurfaceVariant,
            ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: tt.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(label, style: tt.labelSmall?.copyWith(color: color)),
      ],
    );
  }
}
