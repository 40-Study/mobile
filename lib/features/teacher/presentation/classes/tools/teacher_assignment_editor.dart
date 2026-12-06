import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/bloc/assignments/teacher_assignment_editor_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

extension on TimeOfDay {
  String format24() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// Ngày + giờ tách riêng (dd/MM/yyyy · HH:mm) của form bài tập.
class _When {
  DateTime? day;
  TimeOfDay time;
  _When(this.time);
  DateTime? get value => day == null
      ? null
      : DateTime(day!.year, day!.month, day!.day, time.hour, time.minute);
  void set(DateTime? v) {
    if (v == null) return;
    final l = v.toLocal();
    day = DateTime(l.year, l.month, l.day);
    time = TimeOfDay(hour: l.hour, minute: l.minute);
  }
}

/// Form tạo / sửa bài tập lập trình (một cột, chip, công tắc nộp muộn).
class TeacherAssignmentEditor extends StatelessWidget {
  const TeacherAssignmentEditor({
    super.key,
    this.api,
    this.classId,
    this.initial,
  });
  final TeacherApi? api;

  /// Bắt buộc khi tạo mới.
  final String? classId;

  /// Bài đang sửa; null = tạo mới.
  final Map<String, dynamic>? initial;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherAssignmentEditorCubit(
      assignments: teacherRepo<TeacherAssignmentRepository>(
        api,
        TeacherAssignmentRepositoryImpl.new,
      ),
      classId: classId,
      assignmentId: initial == null ? null : '${initial!['id']}',
    ),
    child: _AssignmentEditorForm(initial: initial),
  );
}

class _AssignmentEditorForm extends StatefulWidget {
  const _AssignmentEditorForm({this.initial});
  final Map<String, dynamic>? initial;
  @override
  State<_AssignmentEditorForm> createState() => _AssignmentEditorFormState();
}

// Trường form cục bộ; trạng thái gửi ở TeacherAssignmentEditorCubit
class _AssignmentEditorFormState extends State<_AssignmentEditorForm> {
  late final Map<String, dynamic> _a = widget.initial ?? const {};
  bool get _editing => widget.initial != null;
  late final _title = TextEditingController(text: '${_a['title'] ?? ''}');
  late final _content = TextEditingController(
    text: '${_a['description'] ?? ''}',
  );
  late final _code = TextEditingController(text: '${_a['starter_code'] ?? ''}');
  late final _languages = TextEditingController(
    text: (_a['language'] as List?)?.join(', ') ?? 'python',
  );
  late final _penalty = TextEditingController(
    text: '${_a['late_penalty_percent'] ?? 10}',
  );
  late final _maxDays = TextEditingController(
    text: '${_a['max_late_days'] ?? 3}',
  );
  late final _grace = TextEditingController(
    text: '${_a['grace_period_minutes'] ?? 15}',
  );
  late String _type = '${_a['type'] ?? 'homework'}';
  late String _difficulty = '${_a['difficulty'] ?? 'easy'}';
  late bool _allowLate = _a['allow_late_submission'] == true;
  final _start = _When(const TimeOfDay(hour: 8, minute: 0));
  final _end = _When(const TimeOfDay(hour: 23, minute: 59));
  bool _dirty = false;

  /// Lỗi validate cục bộ (lỗi BE nằm ở state cubit).
  String? _invalid;
  TeacherSubmitState<bool> get _submit =>
      context.read<TeacherAssignmentEditorCubit>().state;
  bool get _busy => _submit.isSubmitting;

  /// Mốc ban đầu (đã làm tròn phút) để chỉ gửi lại khi user đổi
  DateTime? _startInitial, _endInitial;

  @override
  void initState() {
    super.initState();
    _start.set(DateTime.tryParse('${_a['start_time']}'));
    _end.set(DateTime.tryParse('${_a['end_time']}'));
    _startInitial = _start.value;
    _endInitial = _end.value;
  }

  @override
  void dispose() {
    for (final c in [
      _title,
      _content,
      _code,
      _languages,
      _penalty,
      _maxDays,
      _grace,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Ngôn ngữ tách từ ô nhập (bỏ mục trống).
  List<String> get _languageList => _languages.text
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  void _touch(VoidCallback change) => setState(() {
    change();
    _dirty = true;
  });

  // Giữ nguyên luật validate của form cũ
  String? _validate(AppLocalizations l10n) {
    if (_title.text.trim().length < 3 || _content.text.trim().isEmpty) {
      return l10n.teacherAssignmentCreateInvalidTitle;
    }
    if (!['easy', 'medium', 'hard'].contains(_difficulty)) {
      return l10n.teacherAssignmentInvalidDifficulty;
    }
    if (_languageList.isEmpty) {
      return l10n.teacherAssignmentLanguageRequired;
    }
    final start = _start.value, end = _end.value;
    if (start != null && end != null && !end.isAfter(start)) {
      return l10n.teacherAssignmentDeadlineAfterStart;
    }
    for (final (label, c) in [
      (l10n.teacherAssignmentFieldLatePenalty, _penalty),
      (l10n.teacherAssignmentFieldMaxLateDays, _maxDays),
      (l10n.teacherAssignmentFieldGracePeriod, _grace),
    ]) {
      final n = int.tryParse(c.text.trim());
      if (n == null || n < 0 || (c == _penalty && n > 100)) {
        return l10n.teacherFieldInvalid(label);
      }
    }
    return null;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final invalid = _validate(l10n);
    if (invalid != null) {
      setState(() => _invalid = invalid);
      return;
    }
    if (_busy) return;
    _invalid = null;
    final data = <String, dynamic>{
      'title': _title.text.trim(),
      'description': _content.text.trim(),
      'difficulty': _difficulty,
      // BE: PUT language min=1, POST bắt buộc → không bao giờ gửi list rỗng
      if (_languageList.isNotEmpty) 'language': _languageList,
      'starter_code': _code.text,
      // Khi sửa: không gửi lại mốc chưa đổi (tránh làm tròn giây của hạn cũ)
      if (_start.value != null && (!_editing || _start.value != _startInitial))
        'start_time': _start.value!.toUtc().toIso8601String(),
      if (_end.value != null && (!_editing || _end.value != _endInitial))
        'end_time': _end.value!.toUtc().toIso8601String(),
      'allow_late_submission': _allowLate,
      'late_penalty_percent': int.parse(_penalty.text.trim()),
      'max_late_days': int.parse(_maxDays.text.trim()),
      'grace_period_minutes': int.parse(_grace.text.trim()),
    };
    await context.read<TeacherAssignmentEditorCubit>().save(data, type: _type);
  }

  // Lưu xong: bỏ cờ sửa rồi pop true sau frame (PopScope kịp nhận canPop)
  void _onSubmit(BuildContext context, TeacherSubmitState<bool> submit) {
    if (!submit.isSuccess) return;
    _dirty = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, true);
    });
  }

  Future<void> _leave() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final discard = await teacherConfirmSheet(
      context,
      title: l10n.teacherDiscardChangesPrompt,
      confirmLabel: l10n.teacherDiscardChanges,
      cancelLabel: l10n.teacherKeepEditing,
      danger: true,
    );
    if (!discard || !mounted) return;
    setState(() => _dirty = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  Future<void> _pickDay(_When when) async {
    final day = await showDatePicker(
      context: context,
      initialDate: when.day ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (day != null && mounted) _touch(() => when.day = day);
  }

  Future<void> _pickTime(_When when) async {
    final time = await showTimePicker(context: context, initialTime: when.time);
    if (time != null && mounted) _touch(() => when.time = time);
  }

  Widget _gap() => const SizedBox(height: AppSpacing.md);

  Widget _chips(
    Map<String, String> options,
    String value,
    void Function(String) on,
  ) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.xs,
    children: [
      for (final e in options.entries)
        ChoiceChip(
          label: Text(e.value),
          selected: value == e.key,
          onSelected: _busy ? null : (_) => _touch(() => on(e.key)),
        ),
    ],
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
    child: Text(text, style: Theme.of(context).textTheme.labelLarge),
  );

  Widget _field({
    required String label,
    required String text,
    required VoidCallback? onTap,
    Widget? suffix,
  }) => InkWell(
    onTap: _busy ? null : onTap,
    child: InputDecorator(
      isEmpty: text.isEmpty,
      decoration: InputDecoration(
        labelText: label,
        enabled: onTap != null && !_busy,
        suffixIcon: suffix,
      ),
      child: Text(text),
    ),
  );

  Widget _whenRow(String dayLabel, _When when) {
    final l10n = AppLocalizations.of(context)!;
    final day = when.day;
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: _field(
            label: dayLabel,
            text: day == null ? '' : DateFormat('dd/MM/yyyy').format(day),
            onTap: () => _pickDay(when),
            suffix: day == null
                ? const Icon(Icons.calendar_today_outlined)
                : IconButton(
                    tooltip: l10n.teacherToolClearTime,
                    onPressed: _busy
                        ? null
                        : () => _touch(() => when.day = null),
                    icon: const Icon(Icons.clear),
                  ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          flex: 2,
          child: _field(
            label: l10n.teacherAssignmentTime,
            text: day == null ? '' : when.time.format24(),
            onTap: day == null ? null : () => _pickTime(when),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<TeacherAssignmentEditorCubit, TeacherSubmitState<bool>>(
        listener: _onSubmit,
        builder: (context, _) => _form(context),
      );

  Widget _form(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final digits = [FilteringTextInputFormatter.digitsOnly];
    final failure = _submit.failure;
    final error =
        _invalid ??
        (failure == null ? null : teacherFailureMessage(failure, l10n: l10n));
    return PopScope(
      canPop: !_dirty && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _editing
                ? l10n.teacherAssignmentEditTitle
                : l10n.teacherAssignmentNewTitle,
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            if (!_editing) ...[
              _label(l10n.teacherAssignmentFieldType),
              _chips(
                {
                  'homework': l10n.teacherAssignmentTypeHomework,
                  'project': l10n.teacherAssignmentTypeProject,
                },
                _type,
                (v) => _type = v,
              ),
              _gap(),
            ],
            TextField(
              controller: _title,
              enabled: !_busy,
              onChanged: (_) => _markDirty(),
              decoration: InputDecoration(
                labelText: l10n.teacherAssignmentFieldTitle,
              ),
            ),
            _gap(),
            TextField(
              controller: _content,
              enabled: !_busy,
              minLines: 3,
              maxLines: 8,
              onChanged: (_) => _markDirty(),
              decoration: InputDecoration(
                labelText: l10n.teacherAssignmentFieldContent,
              ),
            ),
            _gap(),
            _label(l10n.teacherAssignmentFieldDifficulty),
            _chips(
              {
                'easy': l10n.teacherDifficultyEasy,
                'medium': l10n.teacherDifficultyMedium,
                'hard': l10n.teacherDifficultyHard,
              },
              _difficulty,
              (v) => _difficulty = v,
            ),
            _gap(),
            _whenRow(l10n.teacherAssignmentStartDate, _start),
            _gap(),
            _whenRow(l10n.teacherAssignmentFieldDeadline, _end),
            _gap(),
            TextField(
              controller: _languages,
              enabled: !_busy,
              onChanged: (_) => _markDirty(),
              decoration: InputDecoration(
                labelText: l10n.teacherAssignmentFieldLanguages,
              ),
            ),
            _gap(),
            TextField(
              controller: _code,
              enabled: !_busy,
              minLines: 2,
              maxLines: 8,
              style: const TextStyle(fontFamily: 'monospace'),
              onChanged: (_) => _markDirty(),
              decoration: InputDecoration(
                labelText: l10n.teacherAssignmentFieldStarterCode,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _allowLate,
              onChanged: _busy ? null : (v) => _touch(() => _allowLate = v),
              title: Text(l10n.teacherAssignmentFieldAllowLate),
              subtitle: _allowLate
                  ? Text(
                      l10n.teacherAssignmentLateSummary(
                        _penalty.text,
                        _maxDays.text,
                      ),
                    )
                  : null,
            ),
            if (_allowLate) ...[
              for (final (label, c) in [
                (l10n.teacherAssignmentFieldLatePenalty, _penalty),
                (l10n.teacherAssignmentFieldMaxLateDays, _maxDays),
                (l10n.teacherAssignmentFieldGracePeriod, _grace),
              ]) ...[
                TextField(
                  controller: c,
                  enabled: !_busy,
                  keyboardType: TextInputType.number,
                  inputFormatters: digits,
                  onChanged: (_) => _touch(() {}),
                  decoration: InputDecoration(labelText: label),
                ),
                _gap(),
              ],
            ],
            if (error != null)
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: FilledButton(
              key: const Key('teacher_assignment_editor_save'),
              onPressed: _busy ? null : _save,
              child: Text(
                _busy
                    ? l10n.teacherSaving
                    : _editing
                    ? l10n.save
                    : l10n.teacherAssignmentSaveDraft,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
