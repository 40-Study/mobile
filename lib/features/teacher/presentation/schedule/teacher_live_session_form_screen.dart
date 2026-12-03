import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Lên lịch buổi live cho lớp — POST /livestream (như live-session-modal web).
class TeacherLiveSessionFormScreen extends StatefulWidget {
  const TeacherLiveSessionFormScreen({
    super.key,
    TeacherApi? api,
    this.organizationId,
    this.classId,
  }) : _api = api;
  final TeacherApi? _api;
  final String? organizationId;
  final String? classId;
  @override
  State<TeacherLiveSessionFormScreen> createState() =>
      _TeacherLiveSessionFormScreenState();
}

class _TeacherLiveSessionFormScreenState
    extends State<TeacherLiveSessionFormScreen> {
  late final TeacherApi _api = widget._api ?? TeacherApi();
  late final Future<List<TeacherClassData>> _classes = _loadClasses();
  final _title = TextEditingController();
  final _location = TextEditingController();
  String? _classId;
  late DateTime _date;
  TimeOfDay _start = const TimeOfDay(hour: 20, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 21, minute: 0);
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _classId = widget.classId;
    // Ngày/giờ nhập là giờ VN như lịch BE, không theo múi máy
    _date = teacherVnToday();
  }

  Future<List<TeacherClassData>> _loadClasses() async {
    final all = await teacherAssignedClasses(_api);
    return all
        .where((c) => c.canManage && c.inScope(widget.organizationId))
        .toList();
  }

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    super.dispose();
  }

  String _hhmm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// Mốc UTC của giờ VN đã chọn (như teacherAt).
  DateTime _at(TimeOfDay t) => teacherAt(_date, _hhmm(t));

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
      setState(() => _error = error);
      return;
    }
    // Khoá nút khi đang gửi để tránh tạo trùng
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final id = await teacherCreateLive(
        _api,
        title: title,
        classId: _classId!,
        start: startNow ? null : _at(_start),
        end: startNow ? null : _at(_end),
        location: _location.text.trim(),
      );
      if (!mounted) return;
      if (startNow && id != null) {
        // Bắt đầu ngay = tạo rồi mở buổi để vào phòng
        await Navigator.of(context).pushReplacement(
          teacherRoute<Object?>(
            context,
            builder: (_) => TeacherLiveSessionScreen(api: _api, sessionId: id),
          ),
          result: id,
        );
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.teacherSchedLiveScheduled)));
      Navigator.pop(context, id ?? true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = teacherErrorMessage(e, l10n: l10n);
        });
      }
    }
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherSchedLiveNewTitle)),
      body: FutureBuilder<List<TeacherClassData>>(
        future: _classes,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return TeacherErrorView(
              error: snapshot.error!,
              onRetry: () => Navigator.pop(context),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final classes = snapshot.data!;
          if (_classId != null && !classes.any((c) => c.id == _classId)) {
            _classId = null;
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              DropdownButtonFormField<String>(
                initialValue: _classId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.teacherSchedClass),
                items: [
                  for (final c in classes)
                    DropdownMenuItem(
                      value: c.id,
                      child: Text(c.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: _saving ? null : (v) => setState(() => _classId = v),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _title,
                enabled: !_saving,
                maxLength: 255,
                decoration: InputDecoration(
                  labelText: l10n.teacherSchedLiveTitleField,
                  counterText: '',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _PickField(
                      label: l10n.teacherSchedDate,
                      value: DateFormat('dd/MM/yyyy').format(_date),
                      onTap: _saving ? null : _pickDate,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _PickField(
                      label: l10n.teacherSchedStartTime,
                      value: _hhmm(_start),
                      onTap: _saving ? null : () => _pickTime(false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _PickField(
                label: l10n.teacherSchedEndTime,
                value: _hhmm(_end),
                onTap: _saving ? null : () => _pickTime(true),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _location,
                enabled: !_saving,
                maxLength: 255,
                decoration: InputDecoration(
                  labelText: l10n.teacherSchedLocation,
                  counterText: '',
                ),
              ),
              if (_error != null)
                TeacherNote(text: _error!, tone: TeacherTone.danger),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('teacher_live_new_start_now'),
                  onPressed: _saving ? null : () => _submit(startNow: true),
                  child: Text(l10n.teacherSchedStartNow),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton(
                  key: const Key('teacher_live_new_schedule'),
                  onPressed: _saving ? null : () => _submit(startNow: false),
                  child: Text(
                    _saving ? l10n.teacherSaving : l10n.teacherSchedSchedule,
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
