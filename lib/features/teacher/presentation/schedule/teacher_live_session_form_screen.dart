import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_live_session_form_cubit.dart';
import 'package:study/features/teacher/data/models/teacher_schedule_inputs.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_class_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Lên lịch buổi live cho lớp — POST /livestream (như live-session-modal web).
/// Truyền [session] để sửa buổi đã có — PUT /livestream/:id.
class TeacherLiveSessionFormScreen extends StatelessWidget {
  const TeacherLiveSessionFormScreen({
    super.key,
    TeacherApi? api,
    this.organizationId,
    this.classId,
    this.session,
  }) : _api = api;
  final TeacherApi? _api;
  final String? organizationId;
  final String? classId;

  /// Buổi đang sửa (GET /livestream/:id); null = tạo mới.
  final Map<String, dynamic>? session;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherLiveSessionFormCubit(
      classes: teacherRepo<TeacherClassRepository>(
        _api,
        TeacherClassRepositoryImpl.new,
      ),
      schedule: teacherRepo<TeacherScheduleRepository>(
        _api,
        TeacherScheduleRepositoryImpl.new,
      ),
      organizationId: organizationId,
      editing: session != null,
    )..loadClasses(),
    child: _TeacherLiveSessionFormView(screen: this),
  );
}

class _TeacherLiveSessionFormView extends StatefulWidget {
  const _TeacherLiveSessionFormView({required this.screen});
  final TeacherLiveSessionFormScreen screen;
  @override
  State<_TeacherLiveSessionFormView> createState() =>
      _TeacherLiveSessionFormViewState();
}

class _TeacherLiveSessionFormViewState
    extends State<_TeacherLiveSessionFormView> {
  TeacherLiveSessionFormScreen get _screen => widget.screen;
  TeacherLiveSessionFormCubit get _cubit =>
      context.read<TeacherLiveSessionFormCubit>();
  final _title = TextEditingController();
  final _location = TextEditingController();
  final _description = TextEditingController();
  String? _classId;
  late DateTime _date;
  TimeOfDay _start = const TimeOfDay(hour: 20, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 21, minute: 0);
  int _endDayOffset = 0;

  // Lỗi kiểm tra trên máy (lỗi server nằm trong cubit)
  String? _error;

  // Giá trị ban đầu khi sửa, để chỉ gửi trường đã đổi
  late DateTime _origDate;
  late TimeOfDay _origStart;
  late TimeOfDay _origEnd;

  bool get _editing => _screen.session != null;

  /// BE chỉ cho dời giờ/địa điểm khi buổi chưa bắt đầu.
  bool get _timeLocked => _editing && _screen.session!['status'] != 'scheduled';

  @override
  void initState() {
    super.initState();
    _classId = _screen.classId;
    // Ngày/giờ nhập là giờ VN như lịch BE, không theo múi máy
    _date = teacherVnToday();
    final s = _screen.session;
    if (s != null) {
      _classId = s['class_id']?.toString();
      _title.text = '${s['title'] ?? ''}';
      _location.text = '${s['location'] ?? ''}';
      _description.text = '${s['description'] ?? ''}';
      final start = DateTime.tryParse('${s['scheduled_at']}');
      final end = DateTime.tryParse('${s['scheduled_end_at']}');
      if (start != null) {
        final vn = start.toUtc().add(teacherVnOffset);
        _date = DateTime(vn.year, vn.month, vn.day);
        _start = TimeOfDay(hour: vn.hour, minute: vn.minute);
        final vnEnd = (end ?? start.add(const Duration(hours: 1))).toUtc().add(
          teacherVnOffset,
        );
        _end = TimeOfDay.fromDateTime(vnEnd);
        // Giữ số ngày chênh của buổi qua đêm khi dời ngày bắt đầu.
        _endDayOffset = DateTime.utc(
          vnEnd.year,
          vnEnd.month,
          vnEnd.day,
        ).difference(DateTime.utc(vn.year, vn.month, vn.day)).inDays;
      }
    }
    _origDate = _date;
    _origStart = _start;
    _origEnd = _end;
  }

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  String _hhmm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// Mốc UTC của giờ VN đã chọn (như teacherAt).
  DateTime _at(TimeOfDay t, {int dayOffset = 0}) => teacherAt(
    DateTime(_date.year, _date.month, _date.day + dayOffset),
    _hhmm(t),
  );

  DateTime get _endDate =>
      DateTime(_date.year, _date.month, _date.day + _endDayOffset);

  /// Lưu khi sửa: chỉ gửi trường đổi, kiểm giờ ngay trên máy như BE.
  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final s = _screen.session!;
    final title = _title.text.trim();
    final description = _description.text.trim();
    final location = _location.text.trim();
    final dateChanged = _date != _origDate;
    final sendStart = !_timeLocked && (dateChanged || _start != _origStart);
    final sendEnd = !_timeLocked && (dateChanged || _end != _origEnd);
    String? error;
    if (title.length < 3) {
      error = l10n.teacherSchedTitleInvalid;
    } else if ((sendStart || sendEnd) &&
        !_at(_end, dayOffset: _endDayOffset).isAfter(_at(_start))) {
      error = l10n.teacherSchedEndAfterStart;
    } else if (sendStart && !_at(_start).isAfter(DateTime.now())) {
      error = l10n.teacherSchedFutureOnly;
    }
    if (error != null) {
      _cubit.clearFailure();
      setState(() => _error = error);
      return;
    }
    final titleChanged = title != '${s['title'] ?? ''}'.trim();
    final descChanged = description != '${s['description'] ?? ''}'.trim();
    final locChanged =
        !_timeLocked && location != '${s['location'] ?? ''}'.trim();
    if (!titleChanged &&
        !descChanged &&
        !locChanged &&
        !sendStart &&
        !sendEnd) {
      Navigator.pop(context, false);
      return;
    }
    if (_error != null) setState(() => _error = null);
    final cubit = _cubit;
    await cubit.update(
      '${s['id']}',
      TeacherLiveSessionInput(
        title: titleChanged ? title : null,
        description: descChanged ? description : null,
        start: sendStart ? _at(_start) : null,
        end: sendEnd ? _at(_end, dayOffset: _endDayOffset) : null,
        location: locChanged ? location : null,
      ),
    );
    if (!mounted || !cubit.state.submit.isSuccess) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.teacherLiveEditSaved)));
    Navigator.pop(context, true);
  }

  Future<void> _submit({required bool startNow}) async {
    final l10n = AppLocalizations.of(context)!;
    final title = _title.text.trim();
    String? error;
    if (_classId == null) {
      error = l10n.teacherSchedPickClass;
    } else if (title.length < 3) {
      error = l10n.teacherSchedTitleInvalid;
    } else if (!startNow && !_at(_end).isAfter(_at(_start))) {
      error = l10n.teacherSchedEndAfterStart;
    } else if (!startNow && !_at(_start).isAfter(DateTime.now())) {
      error = l10n.teacherSchedFutureOnly;
    }
    if (error != null) {
      _cubit.clearFailure();
      setState(() => _error = error);
      return;
    }
    if (_error != null) setState(() => _error = null);
    // Cubit khoá nút khi đang gửi để tránh tạo trùng
    final cubit = _cubit;
    await cubit.create(
      TeacherLiveSessionInput(
        title: title,
        classId: _classId,
        start: startNow ? null : _at(_start),
        end: startNow ? null : _at(_end),
        location: _location.text.trim(),
      ),
    );
    final submit = cubit.state.submit;
    if (!mounted || !submit.isSuccess) return;
    final id = submit.result;
    if (startNow && id != null) {
      // Bắt đầu ngay = tạo rồi mở buổi để vào phòng
      await Navigator.of(context).pushReplacement(
        teacherRoute<Object?>(
          context,
          builder: (_) =>
              TeacherLiveSessionScreen(api: _screen._api, sessionId: id),
        ),
        result: id,
      );
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.teacherSchedLiveScheduled)));
    Navigator.pop(context, id ?? true);
  }

  Future<void> _pickDate() async {
    final today = teacherVnToday();
    final date = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(today) ? today : _date,
      firstDate: today,
      lastDate: DateTime(today.year + 2),
    );
    if (date != null && mounted) setState(() => _date = date);
  }

  Future<void> _pickTime(bool end) async {
    final time = await showTimePicker(
      context: context,
      initialTime: end ? _end : _start,
    );
    if (time != null && mounted) {
      setState(() => end ? _end = time : _start = time);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherLiveSessionFormCubit, TeacherLiveSessionFormState>(
        builder: _build,
      );

  Widget _build(BuildContext context, TeacherLiveSessionFormState state) {
    final l10n = AppLocalizations.of(context)!;
    final saving = state.submit.isSubmitting;
    final failure = state.submit.failure;
    final error =
        _error ??
        (failure == null ? null : teacherFailureMessage(failure, l10n: l10n));
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editing ? l10n.teacherLiveEditTitle : l10n.teacherSchedLiveNewTitle,
        ),
      ),
      body: TeacherLoadView<List<TeacherClassData>>(
        state: state.classes,
        onRetry: () => Navigator.pop(context),
        builder: (context, classes) {
          if (_classId != null && !classes.any((c) => c.id == _classId)) {
            _classId = null;
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              if (_timeLocked)
                TeacherNote(
                  key: const Key('teacher_live_edit_locked'),
                  text: l10n.teacherLiveEditLockedNote,
                ),
              if (!_editing) ...[
                DropdownButtonFormField<String>(
                  initialValue: _classId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.teacherSchedClass,
                  ),
                  items: [
                    for (final c in classes)
                      DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: saving
                      ? null
                      : (v) => setState(() => _classId = v),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              TextField(
                key: const Key('teacher_live_form_title'),
                controller: _title,
                enabled: !saving,
                maxLength: 255,
                decoration: InputDecoration(
                  labelText: l10n.teacherSchedLiveTitleField,
                  counterText: '',
                ),
              ),
              if (!_timeLocked) ...[
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _PickField(
                        label: l10n.teacherSchedDate,
                        value: DateFormat('dd/MM/yyyy').format(_date),
                        onTap: saving ? null : _pickDate,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _PickField(
                        label: l10n.teacherSchedStartTime,
                        value: _hhmm(_start),
                        onTap: saving ? null : () => _pickTime(false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _PickField(
                  label: l10n.teacherSchedEndTime,
                  value: _endDayOffset == 0
                      ? _hhmm(_end)
                      : '${_hhmm(_end)} · '
                            '${DateFormat('dd/MM/yyyy').format(_endDate)}',
                  onTap: saving ? null : () => _pickTime(true),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _location,
                  enabled: !saving,
                  maxLength: 255,
                  decoration: InputDecoration(
                    labelText: l10n.teacherSchedLocation,
                    counterText: '',
                  ),
                ),
              ],
              if (_editing) ...[
                const SizedBox(height: AppSpacing.md),
                TextField(
                  key: const Key('teacher_live_form_description'),
                  controller: _description,
                  enabled: !saving,
                  minLines: 2,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: l10n.teacherLiveEditDescription,
                  ),
                ),
              ],
              if (error != null)
                TeacherNote(text: error, tone: TeacherTone.danger),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: _editing
              ? Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: saving
                            ? null
                            : () => Navigator.pop(context, false),
                        child: Text(l10n.cancel),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton(
                        key: const Key('teacher_live_edit_save'),
                        onPressed: saving ? null : _save,
                        child: Text(saving ? l10n.teacherSaving : l10n.save),
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('teacher_live_new_start_now'),
                        onPressed: saving
                            ? null
                            : () => _submit(startNow: true),
                        child: Text(l10n.teacherSchedStartNow),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton(
                        key: const Key('teacher_live_new_schedule'),
                        onPressed: saving
                            ? null
                            : () => _submit(startNow: false),
                        child: Text(
                          saving
                              ? l10n.teacherSaving
                              : l10n.teacherSchedSchedule,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Ô chọn ngày/giờ dạng field phẳng (mở picker khi chạm).
class _PickField extends StatelessWidget {
  const _PickField({required this.label, required this.value, this.onTap});
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadius.md),
    child: InputDecorator(
      decoration: InputDecoration(labelText: label, enabled: onTap != null),
      child: Text(value),
    ),
  );
}
