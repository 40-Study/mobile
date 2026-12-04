import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_student_insights_api.dart';
import 'package:study/features/teacher/presentation/students/teacher_insight_widgets.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Ngưỡng cảnh báo 3 cấp (của tôi / lớp / học viên trong lớp). Đổi là PUT ngay
/// (ghi thay cả dòng của cấp), lỗi thì trả lại giá trị cũ.
class TeacherAlertThresholdsScreen extends StatefulWidget {
  const TeacherAlertThresholdsScreen({
    super.key,
    this.api,
    this.classId,
    this.studentId,
  });
  final TeacherApi? api;
  final String? classId;
  final String? studentId;
  @override
  State<TeacherAlertThresholdsScreen> createState() =>
      _TeacherAlertThresholdsScreenState();
}

class _TeacherAlertThresholdsScreenState
    extends State<TeacherAlertThresholdsScreen> {
  late final TeacherApi _api = widget.api ?? TeacherApi();
  late final Future<List<TeacherClassData>> _classes =
      teacherAssignedClasses(_api).then(
        (all) => all
            .where((c) => !c.archived && !c.substitute && !c.locked)
            .toList(),
        onError: (_) => <TeacherClassData>[],
      );
  final _students = <String, Future<List<TeacherStudentInsight>>>{};
  TeacherThresholdScope _scope = TeacherThresholdScope.teacher;
  late String? _classId = widget.classId;
  late String? _studentId = widget.studentId;
  String _studentName = '';
  TeacherAlertThresholds? _data;
  Object? _error;
  bool _loading = false;
  bool _saving = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    if (widget.studentId != null && widget.classId != null) {
      _scope = TeacherThresholdScope.student;
    }
    _load();
  }

  bool get _ready => switch (_scope) {
    TeacherThresholdScope.teacher => true,
    TeacherThresholdScope.classScope => _classId != null,
    TeacherThresholdScope.student => _classId != null && _studentId != null,
  };

  String get _path =>
      teacherThresholdPath(_scope, classId: _classId, studentId: _studentId);

  Future<void> _load() async {
    final request = ++_request;
    if (!_ready) {
      setState(() {
        _data = null;
        _error = null;
        _loading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await teacherGetThresholds(_api, _path);
      if (!mounted || request != _request) return;
      setState(() => _data = data);
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _data = null;
        _error = error;
      });
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  /// Cập nhật lạc quan rồi PUT đủ values của cấp; lỗi → rollback.
  Future<void> _apply(Map<String, Object> changes) async {
    final old = _data;
    if (old == null || _saving) return;
    var next = old;
    for (final e in changes.entries) {
      next = next.withValue(e.key, e.value);
    }
    final path = _path;
    setState(() {
      _data = next;
      _saving = true;
    });
    try {
      final saved = await teacherPutThresholds(_api, path, next.values);
      if (mounted && path == _path) setState(() => _data = saved);
    } catch (error) {
      if (!mounted) return;
      if (path == _path) setState(() => _data = old);
      teacherInsightSnack(
        context,
        teacherInsightError(error, AppLocalizations.of(context)!),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// "Về mặc định": DELETE dòng của cấp lớp/học viên.
  Future<void> _reset() async {
    if (_saving || _data == null) return;
    final path = _path;
    setState(() => _saving = true);
    try {
      final data = await teacherDeleteThresholds(_api, path);
      if (mounted && path == _path) setState(() => _data = data);
    } catch (error) {
      if (mounted) {
        teacherInsightSnack(
          context,
          teacherInsightError(error, AppLocalizations.of(context)!),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _setScope(TeacherThresholdScope scope) {
    setState(() => _scope = scope);
    _load();
  }

  void _setClass(String classId) {
    if (classId == _classId) return;
    setState(() {
      _classId = classId;
      _studentId = null;
      _studentName = '';
    });
    _load();
  }

  Future<void> _pickStudent() async {
    final classId = _classId;
    if (classId == null) return;
    final l10n = AppLocalizations.of(context)!;
    final future = _students[classId] ??= teacherStudentInsights(
      _api,
      classId: classId,
    );
    final picked = await showModalBottomSheet<TeacherInsightRef>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: TeacherAsyncView<List<TeacherStudentInsight>>(
            load: () => future,
            builder: (context, rows) => ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Text(
                    l10n.teacherThresholdPickStudent,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (rows.isEmpty)
                  AppStateView(
                    icon: Icons.school_outlined,
                    title: l10n.teacherStudentsEmpty,
                  ),
                for (final r in rows)
                  AppListRow(
                    title: r.student.name,
                    onTap: () => Navigator.pop(context, r.student),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _studentId = picked.id;
      _studentName = picked.name;
    });
    await _load();
  }

  String _title(AppLocalizations l10n, String signal) => switch (signal) {
    'absent_streak' => l10n.teacherThresholdAbsent,
    'missed_assignments' => l10n.teacherThresholdMissed,
    'score_drop' => l10n.teacherThresholdScoreDrop,
    'inactive' => l10n.teacherThresholdInactive,
    'ai_needs_attention' => l10n.teacherThresholdAi,
    _ => l10n.teacherThresholdNoParent,
  };

  String _value(
    AppLocalizations l10n,
    TeacherAlertThresholds d,
    String signal,
  ) {
    int n(String f) => d.number(f) ?? 0;
    return switch (signal) {
      'absent_streak' => l10n.teacherThresholdAbsentValue(
        n('absent_consecutive'),
      ),
      'missed_assignments' => l10n.teacherThresholdMissedValue(
        n('missed_consecutive'),
      ),
      'score_drop' => l10n.teacherThresholdScoreDropValue(
        n('score_drop_percent'),
        n('score_window'),
      ),
      'inactive' => l10n.teacherThresholdInactiveValue(n('inactive_days')),
      'ai_needs_attention' => l10n.teacherThresholdAiHint,
      _ => l10n.teacherThresholdNoParentHint,
    };
  }

  String _fieldLabel(AppLocalizations l10n, String field) => switch (field) {
    'absent_consecutive' => l10n.teacherThresholdFieldAbsent,
    'missed_consecutive' => l10n.teacherThresholdFieldMissed,
    'score_drop_percent' => l10n.teacherThresholdFieldPercent,
    'score_window' => l10n.teacherThresholdFieldWindow,
    _ => l10n.teacherThresholdFieldDays,
  };

  /// Sheet nhập số trong khoảng min–max của BE.
  Future<void> _editValues(TeacherThresholdItem item) async {
    final data = _data;
    if (data == null || item.fields.isEmpty || _saving) return;
    final result = await showModalBottomSheet<Map<String, Object>>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _ThresholdSheet(
        title: _title(AppLocalizations.of(context)!, item.signal),
        fields: item.fields,
        initial: {for (final f in item.fields) f.name: data.number(f.name)},
        label: (f) => _fieldLabel(AppLocalizations.of(context)!, f),
      ),
    );
    if (result == null || result.isEmpty || !mounted) return;
    await _apply(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherThresholdsTitle)),
      body: FutureBuilder<List<TeacherClassData>>(
        future: _classes,
        builder: (context, snapshot) {
          final classes = snapshot.data ?? const <TeacherClassData>[];
          return ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              if (_loading || _saving)
                const LinearProgressIndicator(minHeight: 2)
              else
                const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  0,
                ),
                child: SegmentedButton<TeacherThresholdScope>(
                  key: const Key('teacher_thresholds_scope'),
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: TeacherThresholdScope.teacher,
                      label: Text(l10n.teacherThresholdsMine),
                    ),
                    ButtonSegment(
                      value: TeacherThresholdScope.classScope,
                      label: Text(l10n.teacherThresholdsClass),
                    ),
                    ButtonSegment(
                      value: TeacherThresholdScope.student,
                      label: Text(l10n.teacherThresholdsStudent),
                    ),
                  ],
                  selected: {_scope},
                  onSelectionChanged: (s) => _setScope(s.first),
                ),
              ),
              if (_scope != TeacherThresholdScope.teacher) ...[
                if (classes.isEmpty &&
                    snapshot.connectionState == ConnectionState.done)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xl),
                    child: AppStateView(
                      icon: Icons.class_outlined,
                      title: l10n.teacherThresholdNoClasses,
                    ),
                  )
                else
                  TeacherFilterChips(
                    labels: [for (final c in classes) c.name],
                    selected: classes.indexWhere((c) => c.id == _classId),
                    onSelected: (i) => _setClass(classes[i].id),
                  ),
                if (_scope == TeacherThresholdScope.student && _classId != null)
                  AppListRow(
                    key: const Key('teacher_thresholds_student'),
                    title: _studentName.isNotEmpty
                        ? _studentName
                        : _studentId != null
                        ? l10n.teacherStudentFallbackName
                        : l10n.teacherThresholdPickStudent,
                    leading: const Icon(Icons.person_outline_rounded),
                    showChevron: true,
                    onTap: _pickStudent,
                  ),
              ],
              if (_error != null)
                TeacherErrorView(error: _error!, onRetry: _load)
              else if (_data != null)
                ..._items(context, l10n, _data!),
            ],
          );
        },
      ),
      bottomNavigationBar:
          _scope == TeacherThresholdScope.teacher || _data == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                child: OutlinedButton(
                  key: const Key('teacher_thresholds_reset'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _saving ? null : _reset,
                  child: Text(l10n.teacherThresholdReset),
                ),
              ),
            ),
    );
  }

  List<Widget> _items(
    BuildContext context,
    AppLocalizations l10n,
    TeacherAlertThresholds data,
  ) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final own = switch (_scope) {
      TeacherThresholdScope.classScope => l10n.teacherThresholdOwnClass,
      TeacherThresholdScope.student => l10n.teacherThresholdOwnStudent,
      TeacherThresholdScope.teacher => null,
    };
    return [
      TeacherSection(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          0,
        ),
        children: [
          for (final item in teacherThresholdItems)
            InkWell(
              key: Key('teacher_threshold_${item.signal}'),
              onTap: item.fields.isEmpty ? null : () => _editValues(item),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _title(l10n, item.signal),
                            style: tt.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text.rich(
                            TextSpan(
                              text: _value(l10n, data, item.signal),
                              children: [
                                // Nguồn: riêng cấp này / kế thừa cấp trên
                                if (own != null)
                                  TextSpan(
                                    text: data.overrides(item)
                                        ? ' · $own'
                                        : ' · ${l10n.teacherThresholdInherited}',
                                    style: TextStyle(
                                      color: data.overrides(item)
                                          ? cs.primary
                                          : null,
                                    ),
                                  ),
                              ],
                            ),
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      key: Key('teacher_threshold_switch_${item.signal}'),
                      value: data.enabled(item.enabledField),
                      onChanged: _saving
                          ? null
                          : (v) => _apply({item.enabledField: v}),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          0,
        ),
        child: Text(switch (_scope) {
          TeacherThresholdScope.teacher => l10n.teacherThresholdHintTeacher,
          TeacherThresholdScope.classScope => l10n.teacherThresholdHintClass,
          TeacherThresholdScope.student => l10n.teacherThresholdHintStudent,
        }, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
      ),
    ];
  }
}

class _ThresholdSheet extends StatefulWidget {
  const _ThresholdSheet({
    required this.title,
    required this.fields,
    required this.initial,
    required this.label,
  });
  final String title;
  final List<TeacherThresholdField> fields;
  final Map<String, int?> initial;
  final String Function(String field) label;
  @override
  State<_ThresholdSheet> createState() => _ThresholdSheetState();
}

class _ThresholdSheetState extends State<_ThresholdSheet> {
  late final _controllers = {
    for (final f in widget.fields)
      f.name: TextEditingController(text: '${widget.initial[f.name] ?? ''}'),
  };
  final _errors = <String, String?>{};

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final result = <String, Object>{};
    _errors.clear();
    for (final f in widget.fields) {
      final value = int.tryParse(_controllers[f.name]!.text.trim());
      if (value == null || value < f.min || value > f.max) {
        _errors[f.name] = l10n.teacherThresholdInvalid(f.min, f.max);
      } else if (value != widget.initial[f.name]) {
        result[f.name] = value;
      }
    }
    if (_errors.isNotEmpty) {
      setState(() {});
      return;
    }
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            for (final f in widget.fields) ...[
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: Key('teacher_threshold_field_${f.name}'),
                controller: _controllers[f.name],
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: widget.label(f.name),
                  helperText: l10n.teacherThresholdRange(f.min, f.max),
                  errorText: _errors[f.name],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: const Key('teacher_threshold_save'),
              onPressed: _save,
              child: Text(l10n.teacherThresholdSave),
            ),
          ],
        ),
      ),
    );
  }
}
