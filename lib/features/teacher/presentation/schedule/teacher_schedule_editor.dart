import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_rooms.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_room_picker.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class TeacherScheduleEditor extends StatefulWidget {
  const TeacherScheduleEditor({
    super.key,
    required this.api,
    required this.classId,
    this.sessionId,
    this.scheduleId,
    this.recurring = false,
    this.generate = false,
    this.initialDate,
    this.initial = const {},
  });
  final TeacherApi api;
  final String classId;
  final String? sessionId;
  final String? scheduleId;
  final bool recurring;
  final bool generate;
  final DateTime? initialDate;
  final Map<String, dynamic> initial;
  @override
  State<TeacherScheduleEditor> createState() => _TeacherScheduleEditorState();
}

class _TeacherScheduleEditorState extends State<TeacherScheduleEditor> {
  final _form = GlobalKey<FormState>();
  late DateTime _date;
  DateTime? _until;
  late TimeOfDay _start;
  late TimeOfDay _end;
  late int _weekday;
  late TextEditingController _topic;
  late TextEditingController _notes;
  late TextEditingController _room;
  String? _roomId;
  String? _organizationId;
  bool _roomChanged = false;
  bool _dirty = false;
  bool _saving = false;
  Object? _error;
  @override
  void initState() {
    super.initState();
    _date =
        widget.initialDate ??
        DateTime.tryParse(
          '${widget.initial['date'] ?? widget.initial['effective_from']}',
        ) ??
        DateTime.now();
    _until = DateTime.tryParse('${widget.initial['effective_until']}');
    _weekday =
        (widget.initial['day_of_week'] as num?)?.toInt() ?? _date.weekday % 7;
    _start = _parseTime(
      widget.initial['start_time'],
      const TimeOfDay(hour: 8, minute: 0),
    );
    _end = _parseTime(
      widget.initial['end_time'],
      const TimeOfDay(hour: 9, minute: 0),
    );
    _topic = TextEditingController(text: '${widget.initial['topic'] ?? ''}');
    _notes = TextEditingController(text: '${widget.initial['notes'] ?? ''}');
    _room = TextEditingController(text: '${widget.initial['room'] ?? ''}');
    _roomId = widget.initial['room_id']?.toString();
    if (!widget.recurring && !widget.generate) _loadOrganization();
  }

  Future<void> _loadOrganization() async {
    try {
      final detail = TeacherClassData(
        teacherPayload(await widget.api.get('/classes/${widget.classId}')),
      );
      if (mounted) setState(() => _organizationId = detail.organizationId);
    } catch (_) {
      // Save tải lại chi tiết và báo lỗi; không đổi phòng khi chưa có scope.
    }
  }

  Future<void> _generationReport(dynamic response) async {
    if (!mounted) return;
    final t = AppLocalizations.of(context)!;
    final body = response is Map ? response : const <String, dynamic>{};
    final created = body['data'] is List ? (body['data'] as List).length : 0;
    final skipped = teacherList(body['skipped']);
    if (skipped.isEmpty) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.teacherGenerateSummary(created, skipped.length)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final row in skipped)
                ListTile(
                  title: Text('${row['date'] ?? ''}'),
                  subtitle: Text(switch (row['reason']) {
                    'room_busy' => t.teacherGenerateSkippedRoomBusy,
                    'overlap' => t.teacherGenerateSkippedOverlap,
                    'duplicate' => t.teacherGenerateSkippedDuplicate,
                    'cancelled' => t.teacherGenerateSkippedCancelled,
                    _ => t.teacherGenerateSkippedUnknown,
                  }),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.close),
          ),
        ],
      ),
    );
  }

  TimeOfDay _parseTime(dynamic value, TimeOfDay fallback) {
    final parts = teacherTime(value).split(':');
    return parts.length == 2
        ? TimeOfDay(
            hour: int.tryParse(parts[0]) ?? fallback.hour,
            minute: int.tryParse(parts[1]) ?? fallback.minute,
          )
        : fallback;
  }

  // Xoá lịch cố định — có sheet xác nhận
  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final yes = await teacherConfirmSheet(
      context,
      title: l10n.teacherSchedDeleteTitle,
      message: l10n.teacherSchedDeleteMessage,
      confirmLabel: l10n.teacherSchedDelete,
      cancelLabel: l10n.cancel,
      danger: true,
    );
    if (!yes || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.api.delete(
        '/classes/${widget.classId}/schedules/${widget.scheduleId}',
      );
      if (!mounted) return;
      setState(() {
        _dirty = false;
        _saving = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context, 'deleted');
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error;
          _saving = false;
        });
      }
    }
  }

  String _time(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  @override
  void dispose() {
    _topic.dispose();
    _notes.dispose();
    _room.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool end) async {
    final date = await showDatePicker(
      context: context,
      initialDate: end ? _until ?? _date : _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) {
      setState(() {
        if (end) {
          _until = date;
        } else {
          _date = date;
        }
        _dirty = true;
      });
    }
  }

  Future<void> _pickTime(bool end) async {
    final time = await showTimePicker(
      context: context,
      initialTime: end ? _end : _start,
    );
    if (time != null && mounted) {
      setState(() {
        if (end) {
          _end = time;
        } else {
          _start = time;
        }
        _dirty = true;
      });
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    if ((!widget.generate &&
            _end.hour * 60 + _end.minute <= _start.hour * 60 + _start.minute) ||
        (_until != null && _until!.isBefore(_date)) ||
        (widget.generate && _until == null)) {
      setState(() => _error = StateError(l10n.teacherScheduleCheckRange));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final detail = TeacherClassData(
        teacherPayload(await widget.api.get('/classes/${widget.classId}')),
      );
      if (!await teacherScheduleWriteAccess(widget.api, detail)) {
        throw StateError(l10n.teacherScheduleReadOnly);
      }
      final base = '/classes/${widget.classId}';
      Object result = true;
      if (widget.generate) {
        final response = await widget.api.post(
          '$base/sessions/generate',
          data: {
            'start_date': teacherDate(_date),
            'end_date': teacherDate(_until!),
          },
        );
        await _generationReport(response);
      } else {
        final data = widget.recurring
            ? <String, dynamic>{
                'day_of_week': _weekday,
                'start_time': _time(_start),
                'end_time': _time(_end),
                'room': _room.text.trim(),
                'effective_from': teacherDate(_date),
                if (_until != null) 'effective_until': teacherDate(_until!),
              }
            : <String, dynamic>{
                'date': teacherDate(_date),
                'start_time': _time(_start),
                'end_time': _time(_end),
                'topic': _topic.text.trim(),
                'notes': _notes.text.trim(),
                ...teacherRoomUpdate(
                  changed: _roomChanged,
                  roomId: _roomId,
                  creating: widget.sessionId == null,
                ),
              };
        final path = widget.recurring ? '$base/schedules' : '$base/sessions';
        final id = widget.recurring ? widget.scheduleId : widget.sessionId;
        if (id == null) {
          final response = await widget.api.post(path, data: data);
          if (!widget.recurring) {
            result = teacherPayload(response)['id']?.toString() ?? true;
          }
        } else {
          await widget.api.put('$path/$id', data: data);
        }
      }
      if (mounted) {
        setState(() {
          _dirty = false;
          _saving = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.pop(context, result);
        });
      }
    } catch (error) {
      if (widget.generate &&
          error is DioException &&
          error.response?.statusCode == 409 &&
          teacherList(
            (error.response?.data is Map
                ? error.response?.data['skipped']
                : null),
          ).isNotEmpty) {
        await _generationReport(error.response?.data);
      }
      if (mounted) {
        setState(() {
          _error = error;
          _saving = false;
        });
      }
    }
  }

  Future<void> _discard() async {
    if (_saving) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.teacherScheduleUnsavedTitle),
          content: Text(l10n.teacherScheduleUnsavedMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.teacherScheduleKeepEditing),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.teacherScheduleDiscard),
            ),
          ],
        );
      },
    );
    if (discard == true && mounted) {
      setState(() => _dirty = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    String dmy(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    final weekdays = [
      l10n.teacherScheduleWeekdaySun,
      l10n.teacherScheduleWeekdayMon,
      l10n.teacherScheduleWeekdayTue,
      l10n.teacherScheduleWeekdayWed,
      l10n.teacherScheduleWeekdayThu,
      l10n.teacherScheduleWeekdayFri,
      l10n.teacherScheduleWeekdaySat,
    ];
    final rangeError =
        _error is StateError &&
        (_error as StateError).message == l10n.teacherScheduleCheckRange;
    const gap = SizedBox(height: AppSpacing.md);
    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _discard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.generate
                ? l10n.teacherScheduleGenerateTitle
                : widget.recurring
                ? l10n.teacherScheduleRecurringTitle
                : l10n.teacherSchedEditSession,
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: FilledButton(
              key: const Key('teacher_schedule_save'),
              onPressed: _saving ? null : _save,
              child: Text(
                _saving
                    ? l10n.teacherSaving
                    : widget.generate
                    ? l10n.teacherScheduleGenerate
                    : l10n.teacherScheduleSave,
              ),
            ),
          ),
        ),
        body: Form(
          key: _form,
          onChanged: () => setState(() => _dirty = true),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: TeacherNote(
                    tone: TeacherTone.danger,
                    text: rangeError
                        ? (!widget.generate &&
                                  _end.hour * 60 + _end.minute <=
                                      _start.hour * 60 + _start.minute
                              ? l10n.teacherSchedEndAfterStart
                              : l10n.teacherScheduleCheckRange)
                        : l10n.teacherScheduleSaveFailed(
                            teacherErrorMessage(_error!, l10n: l10n),
                          ),
                  ),
                ),
              gap,
              _Field(
                label: widget.recurring || widget.generate
                    ? l10n.teacherScheduleFromDate
                    : l10n.teacherSchedDate,
                value: dmy(_date),
                icon: Icons.calendar_today_outlined,
                onTap: _saving ? null : () => _pickDate(false),
              ),
              if (widget.recurring || widget.generate) ...[
                gap,
                _Field(
                  label: l10n.teacherScheduleToDate,
                  value: _until == null
                      ? (widget.generate
                            ? l10n.teacherScheduleRequired
                            : l10n.teacherScheduleNoLimit)
                      : dmy(_until!),
                  icon: Icons.calendar_today_outlined,
                  onTap: _saving ? null : () => _pickDate(true),
                ),
              ],
              if (!widget.generate) ...[
                gap,
                Row(
                  children: [
                    Expanded(
                      child: _Field(
                        label: l10n.teacherScheduleStart,
                        value: _time(_start),
                        onTap: _saving ? null : () => _pickTime(false),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _Field(
                        label: l10n.teacherScheduleEnd,
                        value: _time(_end),
                        onTap: _saving ? null : () => _pickTime(true),
                      ),
                    ),
                  ],
                ),
                if (widget.recurring) ...[
                  gap,
                  TextFormField(
                    controller: _room,
                    enabled: !_saving,
                    decoration: InputDecoration(
                      labelText: l10n.teacherSchedRoom,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.teacherSchedRepeatWeekly,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  // BE: mỗi lịch cố định là 1 thứ trong tuần
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final i in const [1, 2, 3, 4, 5, 6, 0])
                        ChoiceChip(
                          key: Key('schedule_weekday_$i'),
                          label: Text(weekdays[i]),
                          selected: _weekday == i,
                          onSelected: _saving
                              ? null
                              : (_) => setState(() {
                                  _weekday = i;
                                  _dirty = true;
                                }),
                        ),
                    ],
                  ),
                ] else ...[
                  if (_organizationId != null) ...[
                    gap,
                    TeacherRoomPicker(
                      api: widget.api,
                      organizationId: _organizationId!,
                      roomId: _roomId,
                      inherit: true,
                      enabled: !_saving,
                      onChanged: (id) => setState(() {
                        _roomId = id;
                        _roomChanged = true;
                        _dirty = true;
                      }),
                    ),
                  ],
                  gap,
                  TextFormField(
                    controller: _topic,
                    enabled: !_saving,
                    decoration: InputDecoration(
                      labelText: l10n.teacherSchedContent,
                    ),
                  ),
                  gap,
                  TextFormField(
                    controller: _notes,
                    enabled: !_saving,
                    maxLines: 4,
                    minLines: 2,
                    decoration: InputDecoration(
                      labelText: l10n.teacherScheduleNotes,
                    ),
                  ),
                ],
              ],
              if (widget.recurring && widget.scheduleId != null) ...[
                const SizedBox(height: AppSpacing.xl),
                Center(
                  child: TextButton(
                    key: const Key('teacher_schedule_delete'),
                    style: TextButton.styleFrom(foregroundColor: cs.error),
                    onPressed: _saving ? null : _delete,
                    child: Text(l10n.teacherSchedDeleteRecurring),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ô chọn ngày/giờ phẳng (mở picker khi chạm).
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.value,
    this.onTap,
    this.icon,
  });
  final String label;
  final String value;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadius.md),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        enabled: onTap != null,
        suffixIcon: icon == null ? null : Icon(icon, size: 18),
      ),
      child: Text(value),
    ),
  );
}
