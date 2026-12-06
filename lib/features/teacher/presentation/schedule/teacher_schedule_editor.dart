import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_schedule_editor_cubit.dart';
import 'package:study/features/teacher/data/models/teacher_schedule_inputs.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_room_picker.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_class_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class TeacherScheduleEditor extends StatelessWidget {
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
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = TeacherScheduleEditorCubit(
        classes: teacherRepo<TeacherClassRepository>(
          api,
          TeacherClassRepositoryImpl.new,
        ),
        schedule: teacherRepo<TeacherScheduleRepository>(
          api,
          TeacherScheduleRepositoryImpl.new,
        ),
        classId: classId,
      );
      // Buổi lẻ cần scope tổ chức để chọn phòng
      if (!recurring && !generate) cubit.loadOrganization();
      return cubit;
    },
    child: _TeacherScheduleEditorView(editor: this),
  );
}

class _TeacherScheduleEditorView extends StatefulWidget {
  const _TeacherScheduleEditorView({required this.editor});
  final TeacherScheduleEditor editor;
  @override
  State<_TeacherScheduleEditorView> createState() =>
      _TeacherScheduleEditorState();
}

class _TeacherScheduleEditorState extends State<_TeacherScheduleEditorView> {
  TeacherScheduleEditor get _editor => widget.editor;
  TeacherScheduleEditorCubit get _cubit =>
      context.read<TeacherScheduleEditorCubit>();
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
  bool _roomChanged = false;
  bool _dirty = false;

  // Lỗi kiểm khoảng ngày/giờ trên máy (lỗi server nằm trong cubit)
  bool _rangeError = false;
  @override
  void initState() {
    super.initState();
    _date =
        _editor.initialDate ??
        DateTime.tryParse(
          '${_editor.initial['date'] ?? _editor.initial['effective_from']}',
        ) ??
        DateTime.now();
    _until = DateTime.tryParse('${_editor.initial['effective_until']}');
    _weekday =
        (_editor.initial['day_of_week'] as num?)?.toInt() ?? _date.weekday % 7;
    _start = _parseTime(
      _editor.initial['start_time'],
      const TimeOfDay(hour: 8, minute: 0),
    );
    _end = _parseTime(
      _editor.initial['end_time'],
      const TimeOfDay(hour: 9, minute: 0),
    );
    _topic = TextEditingController(text: '${_editor.initial['topic'] ?? ''}');
    _notes = TextEditingController(text: '${_editor.initial['notes'] ?? ''}');
    _room = TextEditingController(text: '${_editor.initial['room'] ?? ''}');
    _roomId = _editor.initial['room_id']?.toString();
  }

  Future<void> _generationReport(TeacherGenerateReport? report) async {
    if (!mounted || report == null) return;
    final t = AppLocalizations.of(context)!;
    final created = report.created;
    final skipped = report.skipped;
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
    final cubit = _cubit;
    setState(() => _rangeError = false);
    await cubit.delete(_editor.scheduleId!);
    if (!mounted || !cubit.state.submit.isSuccess) return;
    _close(cubit.state.submit.result);
  }

  /// Đóng màn với kết quả (bỏ chặn "chưa lưu" trước).
  void _close(Object? result) {
    setState(() => _dirty = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, result);
    });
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
    if ((!_editor.generate &&
            _end.hour * 60 + _end.minute <= _start.hour * 60 + _start.minute) ||
        (_until != null && _until!.isBefore(_date)) ||
        (_editor.generate && _until == null)) {
      setState(() => _rangeError = true);
      return;
    }
    if (_rangeError) setState(() => _rangeError = false);
    final cubit = _cubit;
    if (_editor.generate) {
      await cubit.generate(from: _date, until: _until!);
      // Báo cáo ngày bị bỏ qua (cả khi BE từ chối 409)
      await _generationReport(cubit.state.report);
    } else {
      await cubit.save(
        _editor.recurring
            ? TeacherScheduleInput.recurring(
                weekday: _weekday,
                from: _date,
                until: _until,
                start: _time(_start),
                end: _time(_end),
                room: _room.text,
              )
            : TeacherScheduleInput.session(
                date: _date,
                start: _time(_start),
                end: _time(_end),
                topic: _topic.text,
                notes: _notes.text,
                roomChanged: _roomChanged,
                roomId: _roomId,
              ),
        id: _editor.recurring ? _editor.scheduleId : _editor.sessionId,
      );
    }
    final submit = cubit.state.submit;
    if (!mounted || !submit.isSuccess) return;
    _close(submit.result);
  }

  Future<void> _discard() async {
    if (_cubit.state.saving) return;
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
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherScheduleEditorCubit, TeacherScheduleEditorState>(
        builder: _build,
      );

  Widget _build(BuildContext context, TeacherScheduleEditorState state) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final saving = state.saving;
    final failure = state.submit.failure;
    final hasError =
        _rangeError ||
        state.readOnly ||
        (state.submit.status == TeacherSubmitStatus.failure && failure != null);
    final organizationId = state.organizationId;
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
    const gap = SizedBox(height: AppSpacing.md);
    return PopScope(
      canPop: !_dirty && !saving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _discard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _editor.generate
                ? l10n.teacherScheduleGenerateTitle
                : _editor.recurring
                ? l10n.teacherScheduleRecurringTitle
                : l10n.teacherSchedEditSession,
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: FilledButton(
              key: const Key('teacher_schedule_save'),
              onPressed: saving ? null : _save,
              child: Text(
                saving
                    ? l10n.teacherSaving
                    : _editor.generate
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
              if (hasError)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: TeacherNote(
                    tone: TeacherTone.danger,
                    text: _rangeError
                        ? (!_editor.generate &&
                                  _end.hour * 60 + _end.minute <=
                                      _start.hour * 60 + _start.minute
                              ? l10n.teacherSchedEndAfterStart
                              : l10n.teacherScheduleCheckRange)
                        : l10n.teacherScheduleSaveFailed(
                            state.readOnly || failure == null
                                ? l10n.teacherScheduleReadOnly
                                : teacherFailureMessage(failure, l10n: l10n),
                          ),
                  ),
                ),
              gap,
              _Field(
                label: _editor.recurring || _editor.generate
                    ? l10n.teacherScheduleFromDate
                    : l10n.teacherSchedDate,
                value: dmy(_date),
                icon: Icons.calendar_today_outlined,
                onTap: saving ? null : () => _pickDate(false),
              ),
              if (_editor.recurring || _editor.generate) ...[
                gap,
                _Field(
                  label: l10n.teacherScheduleToDate,
                  value: _until == null
                      ? (_editor.generate
                            ? l10n.teacherScheduleRequired
                            : l10n.teacherScheduleNoLimit)
                      : dmy(_until!),
                  icon: Icons.calendar_today_outlined,
                  onTap: saving ? null : () => _pickDate(true),
                ),
              ],
              if (!_editor.generate) ...[
                gap,
                Row(
                  children: [
                    Expanded(
                      child: _Field(
                        label: l10n.teacherScheduleStart,
                        value: _time(_start),
                        onTap: saving ? null : () => _pickTime(false),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _Field(
                        label: l10n.teacherScheduleEnd,
                        value: _time(_end),
                        onTap: saving ? null : () => _pickTime(true),
                      ),
                    ),
                  ],
                ),
                if (_editor.recurring) ...[
                  gap,
                  TextFormField(
                    controller: _room,
                    enabled: !saving,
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
                          onSelected: saving
                              ? null
                              : (_) => setState(() {
                                  _weekday = i;
                                  _dirty = true;
                                }),
                        ),
                    ],
                  ),
                ] else ...[
                  if (organizationId != null) ...[
                    gap,
                    TeacherRoomPicker(
                      api: _editor.api,
                      organizationId: organizationId,
                      roomId: _roomId,
                      inherit: true,
                      enabled: !saving,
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
                    enabled: !saving,
                    decoration: InputDecoration(
                      labelText: l10n.teacherSchedContent,
                    ),
                  ),
                  gap,
                  TextFormField(
                    controller: _notes,
                    enabled: !saving,
                    maxLines: 4,
                    minLines: 2,
                    decoration: InputDecoration(
                      labelText: l10n.teacherScheduleNotes,
                    ),
                  ),
                ],
              ],
              if (_editor.recurring && _editor.scheduleId != null) ...[
                const SizedBox(height: AppSpacing.xl),
                Center(
                  child: TextButton(
                    key: const Key('teacher_schedule_delete'),
                    style: TextButton.styleFrom(foregroundColor: cs.error),
                    onPressed: saving ? null : _delete,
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
